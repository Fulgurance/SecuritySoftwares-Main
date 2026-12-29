class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                                          \
                                 --libexecdir=/usr/lib                                   \
                                 --with-secure-path                                      \
                                 --with-all-insults                                      \
                                 --with-env-editor                                       \
                                 #{option(name: "Linux-Pam") ? "--with-pam" : "--without-pam"} \
                                 --docdir=/usr/share/doc/#{versionName}                  \
                                 --with-passprompt=\"Password for %p: \"",
                     path: inSourceBuildPath)
    end

    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath}  \
                                install_uid=#{securityId}                                         \
                                install_gid=#{securityId}                                         \
                                install",
                    path:       inSourceBuildPath)

        if option(name: "Linux-Pam")
            createDirectory(path: "#{stagedPath}etc/pam.d")

            sudoData = <<-CODE
            auth      include     system-auth
            account   include     system-account
            session   required    pam_env.so
            session   include     system-session
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/sudo",data: sudoData)
        end

        createDirectory(path: "#{stagedPath}etc/sudoers.d")

        kdeData = <<-CODE
        Defaults env_keep += KF5_PREFIX
        Defaults env_keep += KF6_PREFIX
        CODE
        writeFile(path: "#{stagedPath}etc/sudoers.d/kde",data: kdeData)

        sudoConfigData = <<-CODE
        Defaults secure_path="/usr/sbin:/usr/bin"
        Defaults timestamp_timeout=0,pwfeedback
        %wheel ALL=(ALL) ALL
        CODE
        writeFile(path: "#{stagedPath}etc/sudoers.d/00-sudo",data: sudoConfigData)
    end

end
