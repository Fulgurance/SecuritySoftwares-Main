class Target < ISM::Software

    def prepare
        super

        replaceFileText(path:       "#{buildPath}/Makefile",
                        text:       "$(LIBDIR)/$(PKGCONFIG_DIR)",
                        newText:    "/usr/lib/pkgconfig")
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "NO_ARLIB=1                                                     \
                                LIBDIR=/usr/lib                                                 \
                                BINDIR=/usr/bin                                                 \
                                SBINDIR=/usr/sbin                                               \
                                DESTDIR=#{stagedPath}  \
                                install",
                    path:       buildPath)
    end

end
