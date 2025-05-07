# Start FROM the base Nginx image build 139
FROM us-central1-docker.pkg.dev/true-shoreline-429816-p2/mne-build/nginx:stable-alpine

# Ensure the www-data user exists
RUN addgroup -g 82 -S www-data || true \
  && adduser -u 82 -D -S -G www-data www-data || true

# Copy in the templated config and static snippets
COPY nginx-conf/nginx.conf.tpl      /etc/nginx/nginx.conf.tpl
COPY nginx-conf/conf.d/default.conf /etc/nginx/conf.d/default.conf
COPY nginx-conf/mime.types          /etc/nginx/mime.types
COPY nginx-conf/fastcgi_params      /etc/nginx/fastcgi_params

# Set ownership for Nginx directories
RUN chown -R www-data:www-data /etc/nginx && chmod -R 755 /etc/nginx \
    && chown -R www-data:www-data /etc/nginx && chmod -R 755 /etc/nginx/conf.d

WORKDIR /opt/

# Ensure necessary directories exist and create symbolic link
RUN mkdir -p /opt/drupal/web/sites/default/files/media && \
    ln -sfn /opt/drupal/web/themes/custom/hprc/images /opt/drupal/web/sites/default/files/media && \
    chown -R nginx:nginx /opt/drupal/web/sites/default/files && \
    chmod -R 755 /opt/drupal/web/sites/default/files

# Copy and mark the entrypoint
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# Expose web port
EXPOSE 80

# Use the entrypoint to render the .tpl at runtime
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["nginx", "-g", "daemon off;"]
