# Start with the official Nginx image - build 135
FROM us-central1-docker.pkg.dev/true-shoreline-429816-p2/mne-build/nginx:stable-alpine

# Ensure the www-data group and user exist
RUN getent group www-data || addgroup -g 82 -S www-data \
    && getent passwd www-data || adduser -u 82 -D -S -G www-data www-data
    
# Set the working directory
WORKDIR /etc/nginx

# Create nginx directory
RUN mkdir -p /etc/nginx
RUN mkdir -p /etc/nginx/conf.d

# Copy the custom Nginx configuration files
COPY ./nginx-conf/nginx.conf.tpl /etc/nginx/nginx.conf.tpl
COPY ./nginx-conf/conf.d/default.conf /etc/nginx/conf.d/default.conf

# Copy the mime.types file
COPY ./nginx-conf/mime.types /etc/nginx/mime.types

# Copy the fastcgi_params file
COPY ./nginx-conf/fastcgi_params /etc/nginx/fastcgi_params

# Set ownership for Nginx directories
RUN chown -R www-data:www-data /etc/nginx && chmod -R 755 /etc/nginx \
    && chown -R www-data:www-data /etc/nginx && chmod -R 755 /etc/nginx/conf.d

WORKDIR /opt/drupal/web/sites/default/files/

# Ensure necessary directories exist and create symbolic link
RUN mkdir -p /opt/drupal/web/sites/default/files/media && \
    ln -sfn /opt/drupal/web/themes/custom/hprc/images /opt/drupal/web/sites/default/files/media && \
    chown -R nginx:nginx /opt/drupal/web/sites/default/files && \
    chmod -R 755 /opt/drupal/web/sites/default/files

# Set the working directory
WORKDIR /var

# Create necessary directories for logs and set ownership
RUN mkdir -p /var/log/nginx && chown -R www-data:www-data /var/log/nginx
    
# Expose port 80 for HTTP traffic
EXPOSE 80

# Define the default command for the container
CMD ["nginx", "-g", "daemon off;"]
