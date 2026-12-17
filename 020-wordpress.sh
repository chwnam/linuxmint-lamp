#!/bin/bash

EMAIL="ep6tri@hotmail.com"
WP_BASE="/home/changwoo/develop/wordpress"

if [ ! -d ~/bin ]; then
    mkdir ~/bin
fi

# Download composer.phar
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
php composer-setup.php
php -r "unlink('composer-setup.php');"
mv composer.phar ~/bin/composer
chmod +x ~/bin/composer

# Download WP-CLI
curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
mv wp-cli.phar ~/bin/wp
chmod +x ~/bin/wp

# Add WP-CLI bash completion
curl -O https://github.com/wp-cli/wp-cli/raw/main/utils/wp-completion.bash
mv wp-completion.bash ~/bin
printf "# WP-CLI BASH completion.\nsource ~/bin/wp-completion.bash\n" | tee -a ~/.bash_profile

# Install subversion
sudo apt install -y subversion

# Directory
echo "<Directory \"$WP_BASE\">
    Require all granted
    AllowOverride all
</Directory>
" > ~/develop/apache2/conf.d/directory.conf

# Apache Virtual Host Template
echo "<VirtualHost *:8080>
  ServerAdmin  $EMAIL
  DocumentRoot ${WP_BASE}/@@@NAME@@@
  ServerName   @@@NAME@@@.wp.site

  ErrorLog  \${APACHE_LOG_DIR}/error-base.log
  CustomLog \${APACHE_LOG_DIR}/access-base.log combined

  RewriteEngine on
  RewriteCond %{SERVER_NAME} =@@@NAME@@@.wp.site
  RewriteRule ^ https://%{SERVER_NAME}:8443%{REQUEST_URI} [END,NE,R=permanent]
</VirtualHost>
<IfModule mod_ssl.c>
<VirtualHost *:8443>
  ServerAdmin  $EMAIL
  DocumentRoot ${WP_BASE}/@@@NAME@@@
  ServerName   @@@NAME@@@.wp.site

  ErrorLog  \${APACHE_LOG_DIR}/error-base.log
  CustomLog \${APACHE_LOG_DIR}/access-base.log combined

  SSLEngine             On
  SSLCertificateFile    /home/changwoo/develop/apache2/certs/wp.site.crt
  SSLCertificateKeyFile /home/changwoo/develop/apache2/certs/cert-key.pem
</VirtualHost>
</IfModule>
" > ~/develop/apache2/vhosts.d/sample.conf.dist
