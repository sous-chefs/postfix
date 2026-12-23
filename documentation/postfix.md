# postfix

Installs, configures, and starts Postfix.

```ruby
postfix 'default' do
  main_settings('relayhost' => '[smtp.example.com]')
end
```

Useful properties include `main_settings`, `master_settings`, `use_alias_maps`, `use_transport_maps`, `use_access_maps`, `use_virtual_aliases`, `use_virtual_aliases_domains`, `use_relay_restrictions_maps`, `aliases`, `transports`, `access`, `virtual_aliases`, `virtual_aliases_domains`, `maps`, and `sasl`.

Set `packages` to replace the platform package list. The resource uses
`service_name` for startup and map notifications, and applies `owner` and
`group` to generated configuration and ordinary maps. SASL files retain
their separate, restricted ownership. For example:

```ruby
postfix 'relay' do
  packages %w(postfix postfix-pcre)
  main_settings biff: false
  master_settings pickup: { maxproc: 2 }
end
```
