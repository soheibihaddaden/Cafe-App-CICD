FROM httpd:2.4

# Apache écoute sur 8080 : un port inférieur à 1024 demanderait les droits root.
RUN sed -i 's/^Listen 80$/Listen 8080/' /usr/local/apache2/conf/httpd.conf \
    && chown -R www-data:www-data /usr/local/apache2/logs

COPY . /usr/local/apache2/htdocs/

USER www-data

EXPOSE 8080
