FROM nginx:alpine

COPY . /usr/share/nginx/html

# Custom Nginx config if needed, otherwise default is fine for simple static
# COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
