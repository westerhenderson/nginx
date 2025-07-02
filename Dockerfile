# Start FROM the base Nginx image build 161
FROM us-central1-docker.pkg.dev/true-shoreline-429816-p2/mne-build/nginx:stable-alpine

# Installing apk packages
RUN apk update && apk add --no-cache busybox-extras nano bash

# Ensure the www-data user exists
RUN addgroup -g 82 -S www-data || true \
  && adduser -u 82 -D -S -G www-data www-data || true

# Copy in the templated config and static snippets
COPY nginx-conf/nginx.conf.tpl      /etc/nginx/nginx.conf.tpl
COPY nginx-conf/conf.d/default.conf /etc/nginx/conf.d/default.conf
COPY nginx-conf/mime.types          /etc/nginx/mime.types
COPY nginx-conf/fastcgi_params      /etc/nginx/fastcgi_params

# Ensure Nginx log directory exists and is properly owned
RUN mkdir -p /var/log/nginx && \
    chown -R root:root /var/log/nginx && \
    chmod 755 /var/log/nginx
    
# Copy and mark the entrypoint
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Make sure Nginx can read its own configs
RUN chown -R www-data:www-data /etc/nginx \
 && chmod -R 755 /etc/nginx

# Expose web port
EXPOSE 80

# Use the entrypoint to render the .tpl at runtime
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
