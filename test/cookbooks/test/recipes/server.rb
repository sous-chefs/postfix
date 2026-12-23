postfix_server 'server' do
  main_settings biff: false
  master_settings pickup: { maxproc: 2 }
end
