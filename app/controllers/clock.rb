JobVacancy::App.controllers :clock do
  post :set_date, map: '/date', csrf_protection: false do
    halt 404 if Padrino.env == :production

    ClockRepository.new.set(Date.parse(params[:date]))
    status 200
  end
end
