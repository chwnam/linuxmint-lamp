#!/bin/bash

# Add sury
set -e
add_repository() {
    if [ "$(id -u)" != "0" ]; then
        SUDO=sudo
    fi
    . /etc/os-release
    VERSION_CODENAME=${UBUNTU_CODENAME}
    ${SUDO} apt-get update
    ${SUDO} apt-get -y install ca-certificates curl
    ${SUDO} curl -sSLo /tmp/debsuryorg-archive-keyring.deb https://packages.sury.org/debsuryorg-archive-keyring.deb
    ${SUDO} dpkg -i /tmp/debsuryorg-archive-keyring.deb
    ${SUDO} rm -f /etc/apt/sources.list.d/php.list
    ${SUDO} tee /etc/apt/sources.list.d/php.sources > /dev/null <<EOF
Types: deb
URIs: https://packages.sury.org/php/
Suites: ${VERSION_CODENAME}
Components: main
Signed-By: /usr/share/keyrings/debsuryorg-archive-keyring.gpg
EOF
    ${SUDO} apt-get update
}
add_repository

PHPVER="8.4"

sudo apt install php$PHPVER php$PHPVER-{bz2,cli,common,curl,gd,http,imagick,intl,mbstring,mcrypt,mysql,raphf,xdebug,xml,yaml,zip} -y

# php.ini
sudo sed -i 's/display_errors = Off/display_errors = On/g' /etc/php/$PHPVER/apache2/php.ini
sudo sed -i 's/post_max_size = 8M/post_max_size = 512M/g' /etc/php/$PHPVER/apache2/php.ini
sudo sed -i 's/upload_max_filesize = 2M/upload_max_filesize = 512M/g' /etc/php/$PHPVER/apache2/php.ini
sudo sed -i 's/;pcre.jit=1/pcre.jit=1/g' /etc/php/$PHPVER/apache2/php.ini

# xdebug
cat "/etc/php/$PHPVER/fpm/conf.d/20-xdebug.ini"

if [ '0' == $(cat /etc/php/$PHPVER/fpm/conf.d/20-xdebug.ini | grep 'xdebug.mode' | wc -l) ]; then
    echo -e "\nxdebug.mode=debug,develop\n" | sudo tee -a /etc/php/$PHPVER/fpm/conf.d/20-xdebug.ini
else
    sudo sed -i 's/xdebug\.mode=.*/xdebug.mode=debug,develop/g' /etc/php/$PHPVER/fpm/conf.d/20-xdebug.ini
fi

