# syntax=docker/dockerfile:1

FROM ruby:3.3.14-alpine3.24

# Add `tzdata` because the Gemfile doesn't successfully add the dependency via geminstall.
# Add `less` because the ruby console attempts to call `less` and errors when it doesn't exist.
# `libpq-dev` is needed to build the `pg` Gem. `postgresql18-client` provides `pg_dump`/`pg_restore`
# for the snapshot Rake tasks
RUN apk add --no-cache build-base \
  nodejs \
  libpq-dev \
  tzdata \
  graphviz \
  postgresql18-client \
  less \
  shared-mime-info

RUN mkdir /app
WORKDIR /app

COPY Gemfile Gemfile.lock ./

# Rails LTS credentials are passed as build secrets (see `secrets` in docker-compose.yml), so they are only
# available during this step and are never stored in the image or its history
RUN --mount=type=secret,id=rails_lts_user,env=RAILS_LTS_USER,required=true \
    --mount=type=secret,id=rails_lts_password,env=RAILS_LTS_PASSWORD,required=true \
    BUNDLE_GEMS__RAILSLTS__COM="$RAILS_LTS_USER:$RAILS_LTS_PASSWORD" bundle install --jobs 8

COPY . ./
