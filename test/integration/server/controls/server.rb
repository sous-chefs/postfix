include_controls 'default'

control 'server' do
  describe file '/etc/postfix/main.cf' do
    its('content') { should match /Configured as master/ }
  end
end

control 'server-overrides' do
  describe command('postconf -h biff') do
    its('stdout') { should match(/^no$/) }
  end

  describe command('postconf -M pickup/fifo') do
    its('stdout') { should match(/^pickup\s+fifo\s+n\s+-\s+n\s+60\s+2\s+pickup/) }
  end
end
