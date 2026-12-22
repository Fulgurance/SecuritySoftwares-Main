class Target < ISM::Software

    def prepareInstallation
        super

        stage = stagedPath
        additions = "#{workPath}/Make-Ca-#{version}-Additions"

        runMakeCommand( arguments:  "DESTDIR=#{stage} install",
                    path:       buildPath)

        createDirectory(path: "#{stage}/etc/ssl/local")

        replaceFileText(    path:   "#{additions}/pkcs11/modules/p11-kit-trust.module",
                            text:   "@STAGE@",
                            newText: stage)

        arguments = ["-D", stage, "-C", "#{additions}/certdata.txt"]

        requiredFiles = ["etc/ssl/certdata.txt",
                         "etc/pki/anchors.md5sums",
                         "etc/pki/tls/certs/ca-bundle.crt",
                         "etc/pki/tls/java/cacerts"]

        if !handleChroot && rootPath != "/"
            arguments << "-l" << "#{rootPath}/etc/ssl/local"
        end

        if option(name: "Nss")
            arguments << "-n"
            requiredFiles << "etc/pki/nssdb/cert9.db" << "etc/pki/nssdb/key4.db" << "etc/pki/nssdb/pkcs11.txt"
        end

        runMakeCaCommand(   executable:     "#{stage}/usr/sbin/make-ca",
                            arguments:      arguments,
                            configuration:  additions,
                            requiredFiles:  requiredFiles)

        replaceFileText(    path:       "#{stage}/etc/pki/anchors.md5sums",
                            text:       "  #{stage}/",
                            newText:    "  /")
    end

end
