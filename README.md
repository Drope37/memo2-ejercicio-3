Job Vacancy Application
=======================

[![pipeline status](https://gitlab.com/fiuba-memo2/jobvacancy/badges/main/pipeline.svg)](https://gitlab.com/fiuba-memo2/jobvacancy/-/commits/main)

This is a typical web application (Ruby) with a relational database (PostgreSQL).
It is built on Padrino (web framework) and Sequel (database access framework).

## Docker Compose Development Setup

A Docker compose setup is provided with the project, to use it you just need to have Docker Compose  installed. With that in place, just execute _start_dev.sh_. This will spin up 2 Postgres instances (one for running the application and another one for running the automated tests) and a ruby container to work inside it. After spinning up the containers, the script with log you into the ruby development container.

## Developing the application

1. Run **_bundle install_**, to install all application dependencies
2. Run **_RACK_ENV=test bundle exec rake_**, to run all tests and ensure everything is properly setup
3. Run **_RACK_ENV=development bundle exec rake db:migrate db:seed_**, to setup the development database
4. Run **_bundle exec padrino start -p 3000 -h 0.0.0.0_**, to start the application

For authenticating as an offerer you can use the credentials offerer@test.com / Passw0rd!

## Running in Production mode

To run the application in production mode (that is: anywhere outside your development machine) no matter where, you should set the following environment variables:

1. RACK_ENV: this variable affects the application behaviour. For all environments outside local development machine it should be set to "production".
2. DATABASE_URL: contains the connection string to the database, it has the form "postgres://.... "
3. PORT: is the port where the application should listen
4. SMTP_X: in production mode the application needs four environment variables in order to send emails (in non-production mode, the mails are not sent but stored in the local file system). The varibales to set are: SMTP_ADDRESS, SMTP_PORT, SMTP_USER and
SMTP_PASS

## Troubleshooting

In case of adding new gem, it may be require to rebuild the containers:

    # stop containers
    docker compose stop

    # remove containers
    docker compose rm

    # start containers forcing rebuild
    docker compose up -d --build --force-recreate

## Commit convention

Every commit message starts with a prefix and the number of the story it belongs to:

    <prefix>-<story>: <description>

| Prefix | When to use it |
|--------|----------------|
| `feat-x` | Adds or changes functionality. When it comes from a TDD cycle, the tests that drove it go in the same commit. |
| `fix-x` | Fixes a defect in functionality that was already committed. |
| `refactor-x` | Changes the structure of the code without changing its behaviour. It adds no tests and it does not share a commit with an implementation. |
| `test-x` | Tests added after the BDD/TDD cycle, covering a case that was already implemented. |
| `doc-x` | Documentation. This includes the Gherkin `.feature` files and specifications such as an `openapi.yml`. |

`x` is the number of the story on the board. Changes that do not belong to any story — this
README, the CI configuration, the development tooling — doesn't use anything.

    feat-1: send the contact information to the offerer
    doc-3: add the applicant list scenarios
    refactor-2: inject the date provider into the job board
    doc: document the commit convention

A commit that implements a story together with the scenario that drives it is a `feat-x`.
The `doc-x` prefix is for commits that only add or change documentation.
