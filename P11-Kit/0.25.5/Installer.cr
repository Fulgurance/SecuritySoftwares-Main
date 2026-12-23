class Target < ISM::Software
    
    def prepare
        @buildDirectory = true
        @buildDirectoryNames["MainBuild"] = "p11-build"
        super

        data = <<-CODE
        #!/bin/sh
        /usr/libexec/make-ca/copy-trust-modifications &&
        /usr/sbin/make-ca -r
        CODE
        writeFile(path: "#{sourcePath}/trust/trust-extract-compat",data: data)
    end

    def configure
        super

        runMesonCommand(arguments:  "setup --wrap-mode=nofallback                                  \
                                    --reconfigure                           \
                                    #{@buildDirectoryNames["MainBuild"]}    \
                                    --prefix=/usr                           \
                                    --buildtype=release                     \
                                    -Dtrust_paths=/etc/pki/anchors",
                        path:   sourcePath)
    end

    def build
        super

        runNinjaCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runNinjaCommand(arguments:      "install",
                        path:           buildPath,
                        environment:    {"DESTDIR" => "#{stagedPath}"})

        createSymlink(   target: "/usr/libexec/p11-kit/trust-extract-compat",
                    path:   "#{stagedPath}usr/bin/update-ca-certificates",
                    type:   :symbolicLinkByOverwrite)

        createSymlink(   target: "./pkcs11/p11-kit-trust.so",
                    path:   "#{stagedPath}usr/lib64/libnssckbi.so",
                    type:   :symbolicLinkByOverwrite)
    end

end
