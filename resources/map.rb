# frozen_string_literal: true

#
# Cookbook:: postfix
# Resource:: map
#

provides :postfix_map
unified_mode true
use '_partial/_common'

property :path, String, name_property: true
property :type, String, desired_state: false
property :content, Hash, default: {}, desired_state: false
property :template_source, String, default: 'maps.erb', desired_state: false
property :separator, String, desired_state: false
property :sensitive, [true, false], default: false, desired_state: false
property :mode, String, default: '0644', desired_state: false
property :postmap, [true, false], default: true, desired_state: false
property :update_command, String, desired_state: false
property :reload_service, [true, false], default: false, desired_state: false
property :restart_service, [true, false], default: false, desired_state: false

action_class do
  include PostfixCookbook::Helpers
end

action :create do
  # The platform default, not hash: EL10 and SUSE 15 build Postfix without Berkeley DB
  map_type = new_resource.type || new_resource.db_type || postfix_db_type
  map_separator = new_resource.separator || postfix_map_separator(map_type)
  # regexp, pcre and the like are read as text, so postmap has nothing to build for them
  compile = new_resource.postmap &&
            (new_resource.update_command || PostfixCookbook::Helpers::POSTMAP_DATABASE_TYPES.include?(map_type))
  # An explicit type builds the same format whatever default_database_type main.cf holds
  command = new_resource.update_command || "#{postfix_postmap_command} #{map_type}:#{new_resource.path}"

  service new_resource.service_name do
    action :nothing
  end

  execute "update-postfix-map-#{new_resource.path}" do
    command command
    environment postfix_path_environment if platform_family?('omnios')
    action :nothing
  end if compile

  template new_resource.path do
    source new_resource.template_source
    owner new_resource.owner
    group new_resource.group || node['root_group']
    mode new_resource.mode
    sensitive new_resource.sensitive
    cookbook 'postfix'
    variables(
      map: new_resource.content,
      settings: new_resource.content,
      separator: map_separator
    )
    notifies :run, "execute[update-postfix-map-#{new_resource.path}]", :immediately if compile
    notifies :reload, "service[#{new_resource.service_name}]" if new_resource.reload_service
    notifies :restart, "service[#{new_resource.service_name}]" if new_resource.restart_service
  end

  # Rebuild a compiled table that is missing while its source is unchanged
  db_file = postfix_map_db_file(new_resource.path, map_type)
  execute "create-postfix-map-#{new_resource.path}" do
    command command
    environment postfix_path_environment if platform_family?('omnios')
    creates db_file
    notifies :reload, "service[#{new_resource.service_name}]" if new_resource.reload_service
    notifies :restart, "service[#{new_resource.service_name}]" if new_resource.restart_service
  end if compile && db_file
end

action :delete do
  map_type = new_resource.type || new_resource.db_type || postfix_db_type
  paths = [new_resource.path, postfix_map_db_file(new_resource.path, map_type)]
  paths << "#{new_resource.path}.dir" if %w(dbm sdbm).include?(map_type)

  service new_resource.service_name do
    action :nothing
  end

  paths.compact.each do |path|
    file path do
      sensitive new_resource.sensitive
      action :delete
      notifies :reload, "service[#{new_resource.service_name}]" if new_resource.reload_service
      notifies :restart, "service[#{new_resource.service_name}]" if new_resource.restart_service
    end
  end
end
