class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super
    end

    def configure
        super

        runMesonCommand(arguments:  "setup --wrap-mode=nofallback                                  \
                                    --reconfigure                           \
                                    #{@buildDirectoryNames["MainBuild"]}    \
                                    --prefix=/usr                           \
                                    --buildtype=release                     \
                                    -Ddocs=disabled                         \
                                    -Dsecuredir=/usr/lib/security           \
                                    -Dsconfigdir=/etc                       \
                                    -Dsystemdunitdir=no                     \
                                    ",
                        path:       sourcePath)
    end

    def build
        super

        runNinjaCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runNinjaCommand(arguments:      "install",
                        path:           buildPath,
                        environment:    {"DESTDIR" => "#{stagedPath}"})

        createDirectory(path: "#{stagedPath}etc/pam.d")

        if !softwareIsInstalled(softwareName: "@SecuritySoftwares-Main:Linux-Pam")
            systemAccountData = <<-CODE
            account   required    pam_unix.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/system-account",data: systemAccountData)

            systemAuthData = <<-CODE
            auth      required    pam_unix.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/system-auth",data: systemAuthData)

            systemSessionData = <<-CODE
            session   required    pam_unix.so
            session   optional    pam_elogind.so
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/system-session",data: systemSessionData)

            systemPasswordData = <<-CODE
            password  required    pam_unix.so       sha512 shadow try_first_pass
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/system-password",data: systemPasswordData)

            if option(name: "Libpwquality")

                otherData = <<-CODE
                auth        required        pam_warn.so
                auth        required        pam_deny.so
                account     required        pam_warn.so
                account     required        pam_deny.so
                password    required        pam_warn.so
                password    required        pam_deny.so
                session     required        pam_warn.so
                session     required        pam_deny.so
                CODE
                writeFile(path: "#{stagedPath}etc/pam.d/other",data: otherData)

            end
        end
    end

end
