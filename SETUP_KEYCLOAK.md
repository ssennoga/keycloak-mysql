# Keycloak is an open-source Identity and Access Management solution that provides features like Single Sign-On (SSO), user federation, and social login. In this project, we use Keycloak to manage authentication and authorization for the Ceramic Shop application. 

## Keycloak Setup
To set up Keycloak for the Ceramic Shop application, follow these steps:
- You can use Docker Compose to run Keycloak locally. Create a `docker-compose.yml` file with the following content:

```yaml
services:
  mysql:
    image: mysql:8.4
    environment:
      MYSQL_DATABASE: keycloak
      MYSQL_USER: keycloak
      MYSQL_PASSWORD: change-me
      MYSQL_ROOT_PASSWORD: root-change-me
    command: --sql-generate-invisible-primary-key=OFF
    volumes:
      - mysql_data:/var/lib/mysql
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-uroot", "-proot-change-me"]
      interval: 10s
      timeout: 5s
      retries: 10
      start_period: 30s

  keycloak:
    image: quay.io/keycloak/keycloak:26.0   # pin a version
    command: start-dev                      # use "start" for production-like
    environment:
      KC_DB: mysql
      KC_DB_URL: jdbc:mysql://mysql:3306/keycloak
      KC_DB_USERNAME: keycloak
      KC_DB_PASSWORD: change-me
      KC_BOOTSTRAP_ADMIN_USERNAME: admin
      KC_BOOTSTRAP_ADMIN_PASSWORD: admin
      KC_HTTP_ENABLED: "true"
      # KC_HOSTNAME: login.example.com   # add for production
    ports:
      - "8080:8080"
    depends_on:
      mysql:
        condition: service_healthy

volumes:
  mysql_data:
```
- Run `docker-compose up -d` to start Keycloak and MySQL.
- Access the Keycloak admin console at `http://localhost:8080` (or your configured hostname) and log in with the admin credentials you set in the environment variables.
- Create a new realm (e.g., `ceramic-shop-realm`).
- Create a new client (e.g., `ceramic-shop-client`) with the following settings:
  - Set Access Type: `public`
  - Set Valid Redirect URIs: `http://localhost:4200/*`
  - (Optional) Create a user (e.g., `ceramicadmin`) for testing purposes.

## Registering an Application
- In the Keycloak admin console, navigate to your realm and go to the "Clients" section.
- Click "Create" to add a new client for your application.
- Set the Client ID (e.g., `ceramic-shop-client`) and select "Public" for Access Type.
- Configure the Valid Redirect URIs to allow your application to redirect after authentication (e.g., `http://localhost:4200/*`).
- Save the client configuration.
- See more details in the [Keycloak documentation](https://www.keycloak.org/getting-started/getting-started-docker).

### [Keycloak Optimization for Production](https://www.keycloak.org/docs/latest/server_installation/#_production)
- Keycloak uses Agroal for connection pooling. The main knobs are the pool size settings and max lifetime (especially important with MySQL).
  Core best practice
  For best performance, set initial = min = max pool size. This avoids the cost of creating connections under load and preserves server-side statement caching.
- MySQL-specific lifetime
  MySQL’s default wait_timeout is 8 hours. Keycloak defaults db-pool-max-lifetime to 7 hours 50 minutes so connections are recycled before the server closes them.
  If you change MySQL’s wait_timeout, set:
  BashKC_DB_POOL_MAX_LIFETIME=7h50m   # or your wait_timeout minus a few minutes
  Failing to do this produces the error “No operations allowed after connection closed” and a warning on startup.
  Practical sizing guidance 
- Start with a fixed pool of 20–50 per Keycloak instance for typical loads. 
- Ensure MySQL’s max_connections is higher than (number of Keycloak pods × pool size) + overhead. 
- Align roughly with HTTP worker threads (http-pool-max-threads, default ~50+ based on CPUs). More DB connections than threads wastes resources; fewer causes waiting. 
- Monitor before increasing: high agroal_awaiting_count does not automatically mean “make the pool bigger” — it can mean the database itself is the bottleneck. In that case prefer larger caches or fewer HTTP threads.
```html
| Setting | Env variable | Default | Recommended approach |
| --- | --- | --- | --- |
| Initial size | KC_DB_POOL_INITIAL_SIZE | 0 | Same as max |
| Min size | KC_DB_POOL_MIN_SIZE | 0 | Same as max |
| Max size | KC_DB_POOL_MAX_SIZE | 100 | Size to your load + headroom |
| Max lifetime | KC_DB_POOL_MAX_LIFETIME | ~7h50m (MySQL) | Slightly under MySQL wait_timeout |
```
```yaml
environment:
  # Connection pool settings
  # Fixed-size pool (best practice)
  KC_DB_POOL_INITIAL_SIZE: "30"
  KC_DB_POOL_MIN_SIZE: "30"
  KC_DB_POOL_MAX_SIZE: "30"

  # MySQL lifetime (adjust if you changed wait_timeout)
  KC_DB_POOL_MAX_LIFETIME: "7h50m"

  # Optional: enable metrics to watch the pool
  KC_METRICS_ENABLED: "true"
  KC_HEALTH_ENABLED: "true"
```
### If you are running MySQL in a Cloud SQL instance, you may want to run the following in your MySQL Cloud SQL instance to create the Keycloak database:
- Create the db;
```sql
CREATE DATABASE keycloak CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```