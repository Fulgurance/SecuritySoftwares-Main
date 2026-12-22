class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super
    end

    def configure
        super

        runCmakeCommand(arguments:  "-DCMAKE_INSTALL_PREFIX=/usr                                \
                                    -DCMAKE_BUILD_TYPE=Release                                  \
                                    -DSBINDIR=/usr/bin                                          \
                                    -DLIBDIR=/usr/lib                                           \
                                    -DSYSCONFDIR=/etc                                           \
                                    -DLOCALSTATEDIR=/var                                        \
                                    -DOPENVAS_DATA_DIR=/var/lib/openvas                         \
                                    -DOPENVAS_FEED_LOCK_PATH=/var/lib/openvas/feed-update.lock  \
                                    -DOPENVAS_RUN_DIR=/run/ospd                                 \
                                    -DOPENVAS_NVT_DIR=/var/lib/openvas/plugins                  \
                                    -DBUILD_WITH_NETSNMP=True                                   \
                                    ..",
                        path:       buildPath)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
