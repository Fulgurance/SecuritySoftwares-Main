class Target < ISM::Software

    def prepareInstallation
        super

        stage = stagedPath
        additions = "#{workspacePath}/Make-Ca-#{version}-Additions"

        runMakeCommand( arguments:  "DESTDIR=#{stage} install",
                    path:       buildPath)

        createDirectory(path: "#{stage}/etc/ssl/local")

        replaceFileText(    path:   "#{additions}/pkcs11/modules/p11-kit-trust.module",
                            text:   "@STAGE@",
                            newText: stage)

        prepareCertificateStore(configuration: additions, nss: option(name: "Nss"))

        replaceFileText(    path:       "#{stage}/etc/pki/anchors.md5sums",
                            text:       "  #{stage}/",
                            newText:    "  /")
    end

end
