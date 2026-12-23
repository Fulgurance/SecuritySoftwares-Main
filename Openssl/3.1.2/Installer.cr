class Target < ISM::Software
    
    def configure
        super

        runLocalTool(name: "Config",
                     arguments: "--prefix=/usr          \
                                 --openssldir=/etc/ssl   \
                                 --libdir=lib            \
                            shared                  \
                            zlib-dynamic",
                     path: buildPath)
    end
    
    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        replaceFileText(path:       "#{buildPath}/Makefile",
                        text:       "INSTALL_LIBS=libcrypto.a libssl.a",
                        newText:    "INSTALL_LIBS=")

        runMakeCommand( arguments:  "MANSUFFIX=ssl DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
