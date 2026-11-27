FROM alpine:3.23
RUN apk add --no-cache busybox-extras \
    && /bin/busybox-extras --list | grep -qx httpd \
    && mkdir -p /www \
    && printf 'Hello from Dockerfile\n' > /www/index.html
EXPOSE 8080
CMD ["/bin/busybox-extras", "httpd", "-f", "-p", "8080", "-h", "/www"]
