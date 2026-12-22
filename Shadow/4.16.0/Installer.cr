class Target < ISM::Software

    def prepare
        super

        replaceFileText(path:       "#{buildPath}/src/Makefile.in",
                        text:       "groups$(EXEEXT) ",
                        newText:    "")

        replaceTextInFiles(path:       "#{buildPath}/man",
                                            filename:   "Makefile.in",
                                            text:       "groups.1 ",
                                            newText:    " ")

        replaceTextInFiles(path:       "#{buildPath}/man",
                                            filename:   "Makefile.in",
                                            text:       "getspnam.3 ",
                                            newText:    " ")

        replaceTextInFiles(path:       "#{buildPath}/man",
                                            filename:   "Makefile.in",
                                            text:       "passwd.5 ",
                                            newText:    " ")

        replaceFileText(path:       "#{buildPath}/etc/login.defs",
                        text:       "/var/spool/mail",
                        newText:    "/var/mail")

        replaceFileText(path:       "#{buildPath}/etc/login.defs",
                        text:       "PATH=/sbin:/bin:/usr/sbin:/usr/bin",
                        newText:    "PATH=/usr/sbin:/usr/bin")

        replaceFileText(path:       "#{buildPath}/etc/login.defs",
                        text:       "PATH=/bin:/usr/sbin",
                        newText:    "PATH=/usr/bin")

        replaceFileText(path:       "#{buildPath}/etc/login.defs",
                        text:       "#ENCRYPT_METHOD DES",
                        newText:    "ENCRYPT_METHOD SHA512")

        createDirectory(path: "#{stagedPath}/usr/bin/")
    end

    def configure
        super

        runConfigureCommand(arguments:  "--sysconfdir=/etc                                                  \
                                    --without-libbsd                                                    \
                                    --with-{b,yes}crypt                                                 \
                                    --disable-static                                                    \
                                    #{option(name: "Cracklib") ? "--with-libcrack" : "--without-libcrack"}    \
                                    #{option(name: "Linux-Pam") ? "--with-libpam" : "--without-libpam"}",
                        path:       buildPath)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "exec_prefix=/usr pamddir= DESTDIR=#{stagedPath} install",
                    path:       buildPath)

        runMakeCommand( arguments:  "-C man DESTDIR=#{stagedPath} install-man",
                    path:       buildPath)

        createDirectory(path: "#{stagedPath}/etc/default")
        createDirectory(path: "#{stagedPath}/etc/pam.d")

        useraddData = <<-CODE
        GROUP=999
        CREATE_MAIL_SPOOL=no
        CODE
        writeFile(path: "#{stagedPath}etc/default/useradd",data: useraddData)

        loginDefsOptions = ["FAIL_DELAY",
                            "FAILLOG_ENAB",
                            "LASTLOG_ENAB",
                            "MAIL_CHECK_ENAB",
                            "OBSCURE_CHECKS_ENAB",
                            "PORTTIME_CHECKS_ENAB",
                            "QUOTAS_ENAB",
                            "CONSOLE MOTD_FILE",
                            "FTMP_FILE NOLOGINS_FILE",
                            "ENV_HZ PASS_MIN_LEN",
                            "SU_WHEEL_ONLY",
                            "CRACKLIB_DICTPATH",
                            "PASS_CHANGE_TRIES",
                            "PASS_ALWAYS_WARN",
                            "CHFN_AUTH ENCRYPT_METHOD",
                            "ENVIRON_FILE"]

        if option(name: "Linux-Pam")
            loginDefsOptions.each do |loginOption|
                replaceFileText(path:       "#{stagedPath}etc/login.defs",
                                text:       "##{loginOption}",
                                newText:    "#{loginOption}")
            end

            loginData = <<-CODE
            auth      optional    pam_faildelay.so  delay=3000000
            auth      requisite   pam_nologin.so
            auth      include     system-auth
            account   required    pam_access.so
            account   include     system-account
            session   required    pam_env.so
            session   required    pam_limits.so
            session   include     system-session
            password  include     system-password
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/login",data: loginData)

            passwdData = <<-CODE
            password  include     system-password
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/passwd",data: passwdData)

            suData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            auth      required    pam_wheel.so use_uid
            account   include     system-account
            session   required    pam_env.so
            session   include     system-session
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/su",data: suData)

            chageData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/chage",data: chageData)

            chfnData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/chfn",data: chfnData)

            chgpasswdData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/chgpasswd",data: chgpasswdData)

            chpasswdData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/chpasswd",data: chpasswdData)

            chshData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/chsh",data: chshData)

            groupaddData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/groupadd",data: groupaddData)

            groupdelData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/groupdel",data: groupdelData)

            groupmemsData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/groupmems",data: groupmemsData)

            groupmodData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/groupmod",data: groupmodData)

            newusersData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/newusers",data: newusersData)

            useraddData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/useradd",data: useraddData)

            userdelData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/userdel",data: userdelData)

            usermodData = <<-CODE
            auth      sufficient  pam_rootok.so
            auth      include     system-auth
            account   include     system-account
            session   include     system-session
            password  required    pam_permit.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/usermod",data: usermodData)
        else
            loginDefsOptions.each do |loginOption|
                replaceFileText(path:       "#{stagedPath}etc/login.defs",
                                text:       "#{loginOption}",
                                newText:    "##{loginOption}")
            end
        end
    end

    def deploy
        super

        runPwconvCommand
        runGrpconvCommand

        if option(name: "Linux-Pam")
            if pathExists?(path: "/etc/login.access", type: :target)
                moveFile(   path: "#{rootPath}etc/login.access",
                            newPath: "#{rootPath}etc/login.access.NOUSE")
            end
            if pathExists?(path: "/etc/limits", type: :target)
                moveFile(   path: "#{rootPath}etc/limits",
                            newPath: "#{rootPath}etc/limits.NOUSE")
            end
        else
            if pathExists?(path: "/etc/login.access.NOUSE", type: :target)
                moveFile(   path: "#{rootPath}etc/login.access.NOUSE",
                            newPath: "#{rootPath}etc/login.access")
            end
            if pathExists?(path: "/etc/limits.NOUSE", type: :target)
                moveFile(   path: "#{rootPath}etc/limits.NOUSE",
                            newPath: "#{rootPath}etc/limits")
            end
        end

    end

end
