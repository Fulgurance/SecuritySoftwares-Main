class Target < ISM::Software

    def prepare
        @buildDirectory = true
        @buildDirectoryNames["MainBuild"] = "src"
        super

        runAutoreconfCommand(   arguments: "-fiv",
                                path: buildPath)
    end

    def configure
        super

        runConfigureCommand(arguments:  "--prefix=/usr          \
                                    --with-systemwide       \
                                    --disable-native-tests  \
                                    --enable-openmp         \
                                    --disable-mpi            \
                                    --disable-opencl         \
                                    --enable-pkg-config     \
                                    --enable-pcap",
                        path:       buildPath,
                        relatedToMainBuild: false)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        createDirectory(path: "#{stagingPath}/etc/john/")
        createDirectory(path: "#{stagingPath}/usr/share/john/")
        createDirectory(path: "#{stagingPath}/usr/bin/")

        moveFile(path: "#{sourcePath}/run/*.conf",newPath: "#{stagingPath}/etc/john/")
        moveFile(path: "#{sourcePath}/run/*.chr",newPath: "#{stagingPath}/etc/john/")
        moveFile(path: "#{sourcePath}/run/password.lst",newPath: "#{stagingPath}/etc/john/")
        moveFile(path: "#{sourcePath}/run/rules",newPath: "#{stagingPath}/etc/john/")
        moveFile(path: "#{sourcePath}/run/ztex",newPath: "#{stagingPath}/etc/john/")

        moveFile(path: "#{sourcePath}/run/lib",newPath: "#{stagingPath}/usr/share/john/")
        moveFile(path: "#{sourcePath}/run/*.pl",newPath: "#{stagingPath}/usr/share/john/")
        moveFile(path: "#{sourcePath}/run/*.py",newPath: "#{stagingPath}/usr/share/john/")

        moveFile(path: "#{sourcePath}/run/john",newPath: "#{stagingPath}/usr/bin/john")
        moveFile(path: "#{sourcePath}/run/mailer",newPath: "#{stagingPath}/usr/bin/john-mailer")

        dirContent(path: "#{stagingPath}/usr/share/john").each do |file|
            fileName = file.lchop(file[0..file.rindex("/")])

            if !isSymlink?(path: file, type: :staged) && !isDir?(path: file, type: :staged)
                if (file[-3..-1] == ".py") || (file[-3..-1] == ".pl")

                    createSymlink(   target: "../share/john/#{fileName}",
                        path:   "#{stagedPath}/usr/bin/#{fileName}",
                        type:   :symbolicLink)

                end
            end
        end
    end

end
