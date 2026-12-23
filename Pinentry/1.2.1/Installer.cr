class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super

    end

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr                                          \
                                 --enable-inside-emacs=#{option(name: "Emacs") ? "yes" : "no"} \
                                 --enable-pinentry-qt=#{option(name: "Qtbase") ? "yes" : "no"}     \
                                 --enable-pinentry-gtk2=#{option(name: "Gtk") ? "yes" : "no"} \
                                 --enable-pinentry-tty",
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
