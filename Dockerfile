FROM alpine:3.23
RUN mkdir -p /www && printf 'Hello from Dockerfile\n' > /www/index.html
EXPOSE 8080
CMD ["httpd", "-f", "-p", "8080", "-h", "/www"]
