# syntax=docker/dockerfile:1
FROM ruby:3.3.14-slim

ARG NODE_MAJOR=22
WORKDIR /rails

# Install OS dependencies, MySQL client dev libs, ImageMagick, and Node.js 22
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential \
      ca-certificates \
      curl \
      default-libmysqlclient-dev \
      git \
      gnupg \
      imagemagick \
      libjemalloc2 \
      libyaml-dev \
      pkg-config && \
    mkdir -p /etc/apt/keyrings && \
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg && \
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_MAJOR}.x nodistro main" > /etc/apt/sources.list.d/nodesource.list && \
    apt-get update -qq && \
    apt-get install --no-install-recommends -y nodejs && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

ENV BUNDLE_PATH="/usr/local/bundle" \
    LD_PRELOAD="/usr/lib/x86_64-linux-gnu/libjemalloc.so.2"

# Install Ruby gems
COPY Gemfile Gemfile.lock* ./
RUN gem install bundler -v '~> 2.5' --no-document && \
    bundle config set --global jobs 4 && \
    bundle install

# Install JS dependencies
COPY package.json package-lock.json* ./
RUN npm install

# Copy application code
COPY . .

RUN chmod +x /rails/docker-entrypoint.sh /rails/bin/* 2>/dev/null || true

ENTRYPOINT ["/rails/docker-entrypoint.sh"]
EXPOSE 3000

CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
