# postfix_config

Renders `main.cf`, `master.cf`, and optional map files. Map files are built before
`main.cf` is rendered so Postfix never references a table that does not exist yet;
the aliases table follows `main.cf` because `newaliases` reads `alias_database` from it.
The `postfix` resource likewise runs `postfix_sasl_auth` before `postfix_config`.

```ruby
postfix_config 'default' do
  main_settings('inet_interfaces' => 'loopback-only')
  use_alias_maps true
  aliases('root' => 'admin@example.com')
end
```

## Overrides and paths

Both settings hashes accept string or symbol keys. Boolean `main_settings`
values render as `yes` or `no`. The default destination list includes a
hostname only once when the short and fully qualified names coincide.

Override individual fields in `master_settings` to retain other fields from
the existing service definition. Integer `wakeup` and `maxproc` are accepted.
New services may omit `args` and `order` and follow ordered entries.
Disabling maildrop or Cyrus also omits its automatic recipient limit.

Transport, access, virtual and relay restriction maps follow `conf_dir`.
Explicit map path attributes still take priority. System aliases remain in
`/etc/aliases` by default. An explicit postmaster alias replaces the default
root entry. Alias names can be symbols.
