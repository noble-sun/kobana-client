# Kobana Client

Ruby client library for integrating with the [Kobana API](https://developers.kobana.com.br/).

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'kobana-client'
```

And then execute:

```bash
bundle install
```

Or install it yourself as:

```bash
gem install kobana-client
```

## Requirements

- Ruby >= 3.1.0
- An active Kobana account with API access
- A valid API token from your Kobana dashboard

## Getting Started

### Configuration

First, obtain your API key from the Kobana dashboard. The API key is different for each environment (sandbox/production).

### Basic Usage

By default this gem uses the sandbox url https://api-sandbox.kobana.com.br/v2 to build the requests.
You can change that by passing `base_url` when instantiating the client.
```ruby
require 'kobana'

client = Kobana::Client.new(
    api_key: 'your_api_key_here',
    base_url: 'https://api.kobana.com.br/v2'
)
```

```ruby
require 'kobana'

client = Kobana::Client.new(api_key: 'your_api_key_here')

# Create a Pix charge
response = client.create_pix_charge(
  amount: 199.88,
  pix_account_uid: 'your_pix_account_uid',
  expire_at: '2025-12-31T23:59:59Z'
)

# Check the response
if response[:status] == "201"
  pix_data = response[:body]
  puts ": #{pix_data[:create_at]}"
else
  puts "Error: #{response[:errors]}"
end
```

## Usage Examples

### Creating a Pix Charge with Optional Parameters

```ruby
response = client.create_pix_charge(
  amount: 150.50,
  pix_account_uid: 'abc123',
  expire_at: '2025-12-31T23:59:59Z',
  options: {
    message: 'Payment for order #1234',
    payer: {
        document_num: "111.321.322-09",
        name: "João da Silva",
        email: "joao@email.com"
    }
  }
)
```

## Environment URLs

| Environment | Base URL |
|-------------|----------|
| Sandbox     | `https://api-sandbox.kobana.com.br/v2` |
| Production  | `https://api.kobana.com.br/v2` |

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `bundle exec rspec` to run the tests.

### Running Tests

```bash
bundle install
bundle exec rspec
```

### Code Quality

```bash
bundle exec rubocop
```

## Resources

- [Kobana API Documentation](https://developers.kobana.com.br/)
- [Pix Charge Endpoint Reference](https://developers.kobana.com.br/v2.0/reference/post_v2-charge-pix)
- [Support](https://support.kobana.com.br/)

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for details.

## Support

- Open an issue on [GitHub](https://github.com/noble-sun/kobana-client/issues)

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
