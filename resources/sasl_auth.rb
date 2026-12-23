# frozen_string_literal: true

#
# Cookbook:: postfix
# Resource:: sasl_auth
#

provides :postfix_sasl_auth
unified_mode true
use '_partial/_common'

property :sasl, Hash, desired_state: false
property :password_file, String, desired_state: false
property :packages, Array, desired_state: false

action_class do
  include PostfixCookbook::Helpers
end

action :create do
  conf_dir = new_resource.conf_dir || postfix_path(:conf_dir)
  package_names = new_resource.packages || postfix_sasl_packages
  password_file = new_resource.password_file || postfix_sasl_password_file(conf_dir)

  package_names.each do |pkg|
    package pkg
  end

  # The postfix resource runs this before postfix_config, which creates conf_dir
  directory ::File.dirname(password_file)

  postfix_map password_file do
    service_name new_resource.service_name
    content(new_resource.sasl || postfix_setting('sasl', {}))
    template_source 'sasl_passwd.erb'
    sensitive true
    mode '0400'
    type(new_resource.db_type || postfix_db_type)
    restart_service true
  end
end
