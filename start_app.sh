#!/bin/sh
set -e
set -x
bundle exec rake db:migrate
bundle exec padrino start -p $PORT -h 0.0.0.0
