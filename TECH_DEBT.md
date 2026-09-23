# Technical debt — JobVacancy

Split into two parts: what was already in the base repository before this development and was left untouched, and what got introduced as part of the changes made here.

## Part 1 — Pre-existing in the base repository, not modified

### 1.1 Primitive obsession in `JobOffer` and `User`

```ruby
# models/job_offer.rb, models/user.rb
def initialize(data = {})
  @title = data[:title]
  # ...
end
```

Both take a positional Hash instead of real keyword arguments — a typo in a key (`data[:titel]`) doesn't raise, it silently assigns `nil`. Already like this in the base repository, before any change made here.

**Risk**: silent typo errors when constructing these objects, with no `ArgumentError` to catch them.

**Why it wasn't touched**: the real fix means changing `BaseRepository#load_object` (`app/repositories/base_repository.rb`), shared by every repository in the project — more surface area than a targeted fix.

**How to fix it**: change both `initialize` methods to explicit keyword arguments, and update `BaseRepository#load_object` to call `.new(**a_record)` instead of `.new(a_record)`.

### 1.2 N+1 in `JobOfferRepository#load_object`

```ruby
# app/repositories/job_offer_repository.rb:30
def load_object(a_record)
  job_offer = super
  # TODO: Eager load user to avoid N+1 queries
  user = UserRepository.new.find(job_offer.user_id)
  job_offer.owner = user
  job_offer
end
```

Each loaded `JobOffer` triggers a separate query to fetch its owner. Listing N offers runs N+1 queries instead of one. The `TODO` was already there in the base repository.

**How to fix it**: use Sequel's `eager_graph`/`eager` to fetch offers and owners in a single query.

### 1.3 `JobApplication.new` is public — `create_for` can be bypassed

```ruby
# models/job_application.rb
def self.create_for(applicant:, offer:, application_date:)
  JobApplication.new(applicant:, offer:, application_date:)
end
```

`create_for` has been a direct passthrough of `.new` since the base repository (originally with positional arguments, now with keyword arguments, but the shape hasn't changed) — it adds no extra validation, and `.new` is still public.

if `create_for` ever grows logic beyond what `initialize` does (logging, firing an event), any code still calling `.new` directly would skip it without anyone noticing.

---

## Part 2 — Introduced as part of this development

The base repository had no hexagonal architecture at all, and no clock-control endpoint. Everything in this section was built from scratch here, along with the tradeoffs that came with it.

### 2.1 Partial hexagonal architecture

The base repository had no `JobBoard` and no ports/adapters — every controller instantiated repositories directly. `JobBoard` was introduced here as the application layer, but only for the routes that needed touching (`get :edit`, `get :apply`, `get :applicants`, `post :apply`, `delete :destroy`). Everything else was left exactly as it was in the base repository:

- `get :my`, `get :index`, `get :latest`, `post :search`, `post :create`, `post :update`, `put :activate`

The project now has two styles coexisting, and that's a direct consequence of introducing the pattern only partially.

Any change to how offers are persisted forces a direct controller edit on those routes, and they can't be tested without a real database.

### 2.2 `JobBoard#notify_offerer` calls the framework's mailer directly

```ruby
# models/job_board.rb
def notify_offerer(job_application)
  JobVacancy::App.deliver(:notification, :contact_info_email, job_application)
end
```

This architecture violation (calling the framework's mailer with no port/adapter in between) already existed in the base repository, but it lived in `JobApplication#process` — the domain calling the framework, the worst possible place for it. It got moved here to `JobBoard`, the application layer, but the same direct dependency was kept instead of being removed with a port. The full alternative (an injected `notifier:` port plus a `MailerNotifier` adapter) was evaluated and deliberately dropped, since for the current size of the project it's more ceremony than it's worth.

If the notification mechanism changes tomorrow, the application layer needs a direct edit instead of just swapping an adapter.

### 2.3 Two mechanisms for "delete applications when an offer is deleted"

Both the `ON DELETE CASCADE` migration and the explicit method in `JobBoard` were built here (the base repository had no cascading delete policy at all). The `CASCADE` was added first at the database level; the explicit decision in code came later:

```ruby
# models/job_board.rb
def remove_offer(offer_id:, user:)
  job_offer = find_owned_offer(offer_id:, user:)
  @job_application_repository.delete_all_for(job_offer)
  @job_offer_repository.destroy(job_offer)
end
```

The migration's `CASCADE` was kept alongside the explicit method, as a safety net against anything that deletes an offer without going through `JobBoard` (an admin script, a console, a future endpoint that forgets to use `remove_offer`). The same business rule now lives in two places: the Ruby code (source of truth, visible, testable) and the SQL schema (silent safety net).

If the business decision changes tomorrow (say, switching from "cascade" to "block deletion when there are applicants"), both places need updating or they drift apart and the actual behavior depends on which one wins.

### 2.4 Data duplicated between `JobApplication` and the embedded `Applicant`

When `age`/`minor?`/`parsed_birth_date` moved from `JobApplication` to `Applicant` (both classes built here — `Applicant` didn't exist in the base repository), `JobApplication` started holding a reference to the `Applicant` (`@applicant`, exposed as `attr_reader :applicant`) on top of its pre-existing flat attributes (`@applicant_email`, `@applicant_name`, `@applicant_surname`, `@applicant_birth_date`), which are still there because ActiveModel validations and persistence (`JobApplicationRepository#changeset`) need them:

```ruby
# models/job_application.rb
def assign_attributes(applicant:, offer:, application_date:)
  @applicant = applicant
  @applicant_email = applicant.email
  @job_offer = offer
  @job_offer_id = offer&.id
  @applicant_name = applicant.name
  @applicant_surname = applicant.surname
  @applicant_birth_date = applicant.birth_date
  @application_date = application_date
end
```

The applicant's name, surname, email and birth date now exist as two copies inside the same object: the embedded `Applicant` and the flattened one on `JobApplication`. Nothing stops one from being mutated without the other, leaving them out of sync.

Low as long as `assign_attributes` stays the only write path (it is today), but it's a trap for anyone who doesn't know this detail and adds an `attr_writer` or mutates `@applicant` after construction.

### 2.5 `POST /clock/date` endpoint with no authentication in dev/test

`app/controllers/clock.rb` doesn't exist in the base repository — it was built from scratch here to set the system date from tests (needed to test rules that depend on "today," like the age restriction, without them breaking as time passes). It has a guard that disables it in production, but in `development`/`test` it's still unauthenticated.

Low in practice (it's a no-op in production), but if the `development`/`test` environment were ever exposed outside the local network, anyone could manipulate the application's clock.


### 2.6 Inconsistent commit conventions

The commit history for this development mixes `feat:`, `fix:`, `refactor:`, `test:` with numbered variants (`feat-1:`, `fix-3:`) with no single convention applied consistently end to end.


