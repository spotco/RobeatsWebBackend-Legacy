sudo rm -rf /var/run/pgbouncer/
sudo mkdir /var/run/pgbouncer/
sudo chown -R pgbouncer:pgbouncer /var/run/pgbouncer/
sudo service pgbouncer start