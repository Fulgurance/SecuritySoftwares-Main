class Target < ISM::Software

    def build
        super

        runMakeCommand( arguments:  "PREFIX=/usr",
                    path:       inSourceBuildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install PREFIX=/usr",
                    path:       inSourceBuildPath)
    end

end
