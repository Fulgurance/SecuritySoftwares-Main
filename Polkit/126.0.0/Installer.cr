class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super
    end

    def configure
        super

        runMesonCommand(arguments:  "setup --wrap-mode=nofallback                                                                  \
                                    --reconfigure                                                           \
                                    #{@buildDirectoryNames["MainBuild"]}                                    \
                                    --prefix=/usr                                                           \
                                    --buildtype=release                                                     \
                                    -Dos_type=\"lfs\"                                                       \
                                    #{option(name: "Elogind") ? "-Dsession_tracking=elogind" : ""}             \
                                    -Dauthfw=#{option(name: "Linux-Pam") ? "pam" : "shadow"}                      \
                                    -Dintrospection=#{option(name: "Gobject-Introspection") ? "true" : "false"}   \
                                    #{option(name: "Js") ? "-Djs_engine=mozjs" : ""}                              \
                                    -Dman=false                                                             \
                                    -Dexamples=false                                                        \
                                    -Dgtk_doc=false                                                         \
                                    -Dtests=false",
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

        if option(name: "Linux-Pam")
            createDirectory(path: "#{stagedPath}etc/pam.d")

            polkitData = <<-CODE
            auth     include        system-auth
            account  include        system-account
            password include        system-password
            session  include        system-session
            CODE
            writeFile(path: "#{stagedPath}etc/pam.d/polkit-1",data: polkitData)
        end

        createDirectory(path: "#{stagedPath}etc/polkit-1/rules.d/")

        adminData = <<-CODE
        polkit.addAdminRule(function(action, subject) {
            return ["unix-group:wheel"];
        });
        CODE
        writeFile(path: "#{stagedPath}etc/polkit-1/rules.d/10-admin.rules",data: adminData)
    end

end
