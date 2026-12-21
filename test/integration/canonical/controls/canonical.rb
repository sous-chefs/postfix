control 'canonical' do
  # Query the configured map instead of inferring a database format from the OS.
  describe command('postmap -q john "$(postconf -h recipient_canonical_maps)"') do
    its('exit_status') { should eq 0 }
    its('stdout.strip') { should eq 'john@doe.com' }
  end

  describe file '/etc/postfix/main.cf' do
    its('content') { should match(%r{^\s*recipient_canonical_maps\s*=.*\/etc\/postfix\/recipient_canonical\s*$}) }
  end
end
