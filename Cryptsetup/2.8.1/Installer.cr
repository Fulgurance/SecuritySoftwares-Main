class Target < ISM::Software

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr  \
                                 --disable-asciidoc  \
                                 --disable-ssh-token",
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

        createDirectory(path: "#{stagedPath}etc/conf.d/")

        if option(name: "Openrc")
            dmcryptData = <<-CODE
            # /etc/conf.d/dmcrypt
            # Global options:
            #----------------

            # How long to wait for each timeout (in seconds).
            dmcrypt_key_timeout=1

            # Max number of checks to perform (see dmcrypt_key_timeout).
            #dmcrypt_max_timeout=300

            # Number of password retries.
            dmcrypt_retries=5

            CODE
            writeFile(path: "#{stagedPath}etc/conf.d/dmcrypt",data: dmcryptData)

            prepareOpenrcServiceInstallation(   path:   "#{workPath}/Dmcrypt-Init.d",
                                                name:   "dmcrypt")
        end
    end

    def deploy
        if autoDeployServices
            if option(name: "Openrc")
                runRcUpdateCommand(arguments: "add dmcrypt boot")
            end
        end
    end

end
