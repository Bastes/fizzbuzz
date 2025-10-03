# Fizzbuzz

## Getting started

### Run locally

To start your Phoenix server locally:

* Run `mix setup` to install and setup dependencies
* Run `mix ecto.setup` to create the database
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`

To run the tests:

* Run `MIX_ENV=test ecto.setup` to create the test database
* Run the tests with `mix test`
* Run the tests automatically with each change with `mix test.watch`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

### Run dockerized

#### Development mode

* Run `docker-compose build` to build the containers
* Run `docker-compose up` to start the server and database services
* Run `docker-compose exec mix ecto.setup` to create the database

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

To run the tests:

* Run `docker-compose -e MIX_ENV=test exec app mix ecto.setup` to create the test database
* Run the tests with `docker-compose exec app mix test`
* Run the tests automatically with each change with `docker-compose exec app mix test.watch`

#### Production mode

* Run `docker-compose -f docker-compose.prod.yml build` to build the containers
* Run `docker-compose up` to start the server and database services
* Run `docker-compose -f docker-compose.prod.yml exec db createdb -U postgres -h localhost -p 5432 fizzbuzz_prod`
  to create the database
* Run `docker-compose -f docker-compose.prod.yml exec app /app/bin/fizzbuzz eval "Fizzbuzz.Release.migrate"`
  to run the database migrations

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).

### Use

Get a classic fizzbuzz with:

```bash
curl "http://localhost:4000/api/fizzbuzz?int1=3&int2=5&str1=fizz&str2=buzz&limit=100"
```

Get the most used query with:

```bash
curl "http://localhost:4000/api/most_used"
```

## Learn more

* Official website: https://www.phoenixframework.org/
* Guides: https://hexdocs.pm/phoenix/overview.html
* Docs: https://hexdocs.pm/phoenix
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix
