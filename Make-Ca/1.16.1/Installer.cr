class Target < ISM::Software

    def download
        super

        downloadMakeCaData( link:       "https://raw.githubusercontent.com/mozilla/nss/8c60e757c30b1b239bae46532b4f6d4ebb1e1cad/lib/ckfw/builtins/certdata.txt",
                            checksum:   "7882e470770ab063dcefe30758fe2d266d9be9fa239fd8f8f4bf501a4d750c78d7a66f058f9c1125f98e2da762a2052e2c17ba7c737d58d34d622bbff1dd38cf")
    end

    def prepareInstallation
        super

        makeSource( arguments:  "DESTDIR=#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath} install",
                    path:       buildDirectoryPath)

        makeDirectory("#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}/etc/ssl/local")

        runMakeCaCommand(nss: option("Nss"))
    end

end
