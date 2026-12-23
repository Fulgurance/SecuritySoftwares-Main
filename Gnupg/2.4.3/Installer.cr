class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super

    end

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --localstatedir=/var    \
                                 --sysconfdir=/etc       \
                                 --docdir=/usr/share/doc/gnupg-2.4.3",
                     path: buildPath)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
