class Target < ISM::Software

    def build
        super

        makeSource( arguments:  "PREFIX=/usr",
                    path:       buildDirectoryPath)
    end

    def prepareInstallation
        super

        makeSource( arguments:  "DESTDIR=#{builtSoftwareDirectoryPath}/#{rootPath} install PREFIX=/usr",
                    path:       buildDirectoryPath)
    end

end
