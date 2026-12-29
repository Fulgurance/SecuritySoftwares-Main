class Target < ISM::Software

    def prepare
        super

        runAutoreconfCommand(   arguments: "-fiv",
                                path: sourcePath)
    end

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 --with-systemwide       \
                                 --disable-native-tests  \
                                 --enable-openmp         \
                                 --disable-mpi            \
                                 --disable-opencl         \
                                 --enable-pkg-config     \
                                 --enable-pcap",
                     path: "#{inSourceBuildPath}/src")
    end

    def build
        super

        runMakeCommand(path: "#{inSourceBuildPath}/src")
    end
    
    def prepareInstallation
        super

        createDirectory(path: "#{stagingPath}/etc/john/")
        createDirectory(path: "#{stagingPath}/usr/share/john/")
        createDirectory(path: "#{stagingPath}/usr/bin/")

        moveFile(path: "#{inSourceBuildPath}/run/*.conf",newPath: "#{stagingPath}/etc/john/")
        moveFile(path: "#{inSourceBuildPath}/run/*.chr",newPath: "#{stagingPath}/etc/john/")
        moveFile(path: "#{inSourceBuildPath}/run/password.lst",newPath: "#{stagingPath}/etc/john/")
        moveFile(path: "#{inSourceBuildPath}/run/rules",newPath: "#{stagingPath}/etc/john/")
        moveFile(path: "#{inSourceBuildPath}/run/ztex",newPath: "#{stagingPath}/etc/john/")

        moveFile(path: "#{inSourceBuildPath}/run/lib",newPath: "#{stagingPath}/usr/share/john/")
        moveFile(path: "#{inSourceBuildPath}/run/*.pl",newPath: "#{stagingPath}/usr/share/john/")
        moveFile(path: "#{inSourceBuildPath}/run/*.py",newPath: "#{stagingPath}/usr/share/john/")

        moveFile(path: "#{inSourceBuildPath}/run/john",newPath: "#{stagingPath}/usr/bin/john")
        moveFile(path: "#{inSourceBuildPath}/run/mailer",newPath: "#{stagingPath}/usr/bin/john-mailer")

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
