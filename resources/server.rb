# frozen_string_literal: true

#
# Cookbook:: postfix
# Resource:: server
#

provides :postfix_server
unified_mode true
use '_partial/_common'

property :main_settings, Hash, default: {}
property :master_settings, Hash, default: {}

action :create do
  postfix new_resource.name do
    mail_type 'master'
    service_name new_resource.service_name
    owner new_resource.owner
    group new_resource.group if new_resource.group
    db_type new_resource.db_type if new_resource.db_type
    conf_dir new_resource.conf_dir if new_resource.conf_dir
    main_settings({ 'inet_interfaces' => 'all' }.merge(new_resource.main_settings))
    master_settings new_resource.master_settings
  end
end
