FROM ruby:4.0.10-alpine3.23@sha256:98c61bdf3fb06b4a50271f080052578650ad164b51ca1323aa1dd3ccf5686297 AS build

RUN apk update && apk upgrade && \
    apk add --no-cache git openssh build-base gcc wget git

COPY Gemfile Gemfile.lock ./

RUN gem install bundler:4.0.11 && \
    bundle config set without 'development test' && \
    bundle install

FROM ruby:4.0.10-alpine3.23@sha256:98c61bdf3fb06b4a50271f080052578650ad164b51ca1323aa1dd3ccf5686297 AS runtime

RUN apk add --no-cache bash

COPY --from=build /usr/local/bundle /usr/local/bundle

WORKDIR /opt/representer

COPY . .

ENTRYPOINT ["sh", "/opt/representer/bin/run.sh"]
