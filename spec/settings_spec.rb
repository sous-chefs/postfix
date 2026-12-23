# frozen_string_literal: true

require 'spec_helper'

describe 'Postfix configuration overrides' do
  platform 'ubuntu', '24.04'
  step_into(*postfix_step_into)

  context 'with custom settings and an alternate service' do
    automatic_attributes['hostname'] = 'relay'
    automatic_attributes['fqdn'] = 'relay'

    recipe do
      postfix 'relay' do
        conf_dir '/etc/relay'
        service_name 'relay'
        owner 'mailer'
        group 'mail'
        packages %w(postfix postfix-pcre)
        main_settings biff: true, smtp_use_tls: false, myhostname: 'mail.example.org'
        master_settings smtp: { maxproc: 40 }, maildrop: { active: false },
                        extra: { active: true, type: 'unix', command: 'smtp', wakeup: 55 }
        use_transport_maps true
        use_virtual_aliases true
        virtual_aliases 'root@example.org' => %w(alice bob)
        use_alias_maps true
        aliases postmaster: 'ops'
      end
    end

    let(:main) { '/etc/relay/main.cf' }
    let(:master) { '/etc/relay/master.cf' }

    it 'honours overrides, removes duplicate keys and recognises booleans' do
      is_expected.to render_file(main).with_content(/^biff = yes$/)
      is_expected.not_to render_file(main).with_content(/^biff = no$/)
      is_expected.to render_file(main).with_content(/^smtp_use_tls = no$/)
      is_expected.to render_file(main).with_content(/^myhostname = mail\.example\.org/)
      is_expected.to render_file(main).with_content(/^mydestination = relay, localhost.localdomain, localhost$/)
      is_expected.not_to render_file(main).with_content(/^maildrop_destination_recipient_limit/)
    end

    it 'inherits unchanged fields, accepts integer limits and appends new services' do
      is_expected.to render_file(master).with_content(/^smtp\s+inet\s+n\s+-\s+n\s+-\s+40\s+smtpd$/)
      is_expected.to render_file(master).with_content(/^extra\s+unix\s+-\s+-\s+-\s+55\s+-\s+smtp$/)
      is_expected.not_to render_file(master).with_content(/^maildrop\s/)
    end

    it 'uses the instance directory and ownership throughout' do
      is_expected.to create_template(main).with(owner: 'mailer', group: 'mail')
      is_expected.to create_template('/etc/relay/transport').with(owner: 'mailer', group: 'mail')
      is_expected.to render_file(main).with_content('transport_maps = hash:/etc/relay/transport')
      is_expected.to render_file('/etc/relay/virtual').with_content(/^root@example.org alice, bob$/)
      is_expected.to render_file('/etc/aliases').with_content(/^postmaster: ops$/)
      is_expected.not_to render_file('/etc/aliases').with_content(/^postmaster:\s+root$/)
    end

    it 'uses the specified package list and service for lifecycle actions and map notifications' do
      is_expected.to install_package(%w(postfix postfix-pcre))
      is_expected.to start_service('relay')
      expect(chef_run.template('/etc/relay/virtual')).to notify('service[relay]').to(:restart)
    end
  end

  context 'with a server wrapper' do
    recipe do
      postfix_server 'server' do
        main_settings mydestination: ['example.org']
        master_settings pickup: { active: false }
        service_name 'relay'
      end
    end

    it 'preserves explicit destinations and the server listener default' do
      is_expected.to render_file('/etc/postfix/main.cf').with_content(/^mydestination = example.org$/)
      is_expected.to render_file('/etc/postfix/main.cf').with_content(/^inet_interfaces = all$/)
      is_expected.not_to render_file('/etc/postfix/master.cf').with_content(/^pickup\s/)
      is_expected.to start_service('relay')
    end
  end

  context 'with retired maps' do
    recipe do
      postfix_map '/etc/postfix/retired' do
        type 'dbm'
        reload_service true
        action :delete
      end
      postfix_map '/etc/postfix/pattern' do
        type 'regexp'
        action :delete
      end
    end

    it 'removes the source and only matching compiled files' do
      %w(retired retired.pag retired.dir pattern).each do |name|
        is_expected.to delete_file("/etc/postfix/#{name}")
      end
      is_expected.not_to delete_file('/etc/postfix/pattern.db')
      expect(chef_run.file('/etc/postfix/retired.pag')).to notify('service[postfix]').to(:reload)
    end
  end
end
