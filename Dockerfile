FROM ruby:3.2-alpine

RUN apk add --no-cache \
  build-base \
  postgresql-dev \
  nodejs \
  npm \
  git \
  bash \
  tzdata \
  yaml-dev

WORKDIR /app

COPY Gemfile ./
COPY Gemfile.lock* ./
RUN bundle install

COPY . .

RUN chmod +x docker-entrypoint.sh bin/*

ENTRYPOINT ["./docker-entrypoint.sh"]

EXPOSE 3000

CMD ["./bin/rails", "server", "-b", "0.0.0.0"]
