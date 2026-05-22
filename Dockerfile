FROM nginx:alpine

# remove default config
RUN rm /etc/nginx/conf.d/default.conf

# copy custom nginx config
COPY nginx.conf /etc/nginx/conf.d/grao.conf

# copy app
COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80
