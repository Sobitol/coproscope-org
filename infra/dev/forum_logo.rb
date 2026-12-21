# Met le logo du forum (fichier fourni dans /tmp/logo.svg).
admin = User.find_by_username(ENV["FORUM_ADMIN_USER"]) || Discourse.system_user
chemin = "/tmp/logo.svg"
upload = UploadCreator.new(File.open(chemin), "coproscope-logo.svg", for_site_setting: true).create_for(admin.id)
if upload.persisted?
  SiteSetting.logo = upload
  SiteSetting.logo_small = upload
  SiteSetting.favicon = upload
  puts "LOGO OK"
else
  puts "LOGO REFUSE : #{upload.errors.full_messages.join(' ; ')}"
end
