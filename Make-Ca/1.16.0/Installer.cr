class Target < ISM::Software

    def prepareInstallation
        super

        stage = File.expand_path("#{builtSoftwareDirectoryPath}#{Ism.settings.rootPath}")
        additions = "#{workDirectoryPath}/Make-Ca-#{version}-Additions"

        makeSource( arguments:  "DESTDIR=#{stage} install",
                    path:       buildDirectoryPath)

        makeDirectory("#{stage}/etc/ssl/local")

        fileReplaceText(    path:   "#{additions}/pkcs11/modules/p11-kit-trust.module",
                            text:   "@STAGE@",
                            newText: stage)

        arguments = ["-D", stage, "-C", "#{additions}/certdata.txt"]

        requiredFiles = ["etc/ssl/certdata.txt",
                         "etc/pki/anchors.md5sums",
                         "etc/pki/tls/certs/ca-bundle.crt",
                         "etc/pki/tls/java/cacerts"]

        if !Ism.targetSystemInformation.handleChroot && Ism.settings.rootPath != "/"
            arguments << "-l" << "#{Ism.settings.rootPath}/etc/ssl/local"
        end

        if option("Nss")
            arguments << "-n"
            requiredFiles << "etc/pki/nssdb/cert9.db" << "etc/pki/nssdb/key4.db" << "etc/pki/nssdb/pkcs11.txt"
        end

        runMakeCaCommand(   executable:     "#{stage}/usr/sbin/make-ca",
                            arguments:      arguments,
                            configuration:  additions,
                            requiredFiles:  requiredFiles)

        fileReplaceText(    path:       "#{stage}/etc/pki/anchors.md5sums",
                            text:       "  #{stage}/",
                            newText:    "  /")
    end

end
