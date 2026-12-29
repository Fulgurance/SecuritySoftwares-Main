class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Config",
                     arguments: "--prefix=/usr          \
                                 --openssldir=/etc/ssl   \
                                 --libdir=lib            \
                            shared                  \
                            zlib-dynamic",
                     path: inSourceBuildPath)
    end
    
    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        replaceFileText(path:       "#{inSourceBuildPath}/Makefile",
                        text:       "INSTALL_LIBS=libcrypto.a libssl.a",
                        newText:    "INSTALL_LIBS=")

        runMakeCommand( arguments:  "MANSUFFIX=ssl DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
