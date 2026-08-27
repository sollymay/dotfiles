-- Extra autostart processes.
-- o.launch_on_start("my-service")

-- Unlock the GNOME keyring with the login password once at session start.
-- (SDDM autologin means PAM never hands a real password to the keyring.)
o.launch_on_start("omarchy-keyring-unlock")
