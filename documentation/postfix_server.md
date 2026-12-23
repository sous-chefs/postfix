# postfix_server

Configures Postfix as a relay/server by setting `mail_type` to `master` and `inet_interfaces` to `all`.

```ruby
postfix_server 'default'
```

Set `main_settings` to override individual parameters, including
`inet_interfaces`. Use `master_settings` for service definitions.
The wrapper forwards `conf_dir`, `owner`, `group`, `db_type` and
`service_name` to the underlying Postfix resource.
