class Target < ISM::Software

    def build
        super

        runMakeCommand( arguments:  "PREFIX=/usr",
                    path:       buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install PREFIX=/usr",
                    path:       buildPath)
    end

end
