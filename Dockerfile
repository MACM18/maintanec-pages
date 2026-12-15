FROM nginx:alpine

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf

# Remove default nginx static assets
RUN rm -rf /usr/share/nginx/html/*

# Copy MACM error pages
COPY public/ /usr/share/nginx/html/

# Expose port 80
EXPOSE 80

# Let Docker/Dokploy distinguish a running Nginx process from a healthy HTTP
# service without generating a normal access-log entry.
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/healthz || exit 1

CMD ["nginx", "-g", "daemon off;"]
