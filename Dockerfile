# syntax=docker/dockerfile:1.7
FROM nginx:1.28.2-alpine AS runtime

RUN sed -i 's|^user  nginx;|# user nginx;|' /etc/nginx/nginx.conf && \
    sed -i 's|/run/nginx.pid|/tmp/nginx.pid|g' /etc/nginx/nginx.conf && \
    sed -i 's|/var/run/nginx.pid|/tmp/nginx.pid|g' /etc/nginx/nginx.conf && \
    rm -f /etc/nginx/conf.d/default.conf

COPY nginx.conf /etc/nginx/conf.d/site.conf
COPY index.html robots.txt /usr/share/nginx/html/
COPY assets /usr/share/nginx/html/assets

RUN chown -R 1000:1000 /var/cache/nginx /var/log/nginx /etc/nginx/conf.d /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1

USER 1000:1000

CMD ["nginx", "-g", "daemon off;"]
