class Target < ISM::Software

    def build
        super

        runMakeCommand( arguments: "PREFIX=/usr         \
                                SHARED=1            \
                                PRODUCTION=1        \
                                ENABLE_BRAIN=1      \
                                USE_SYSTEM_LZMA=0   \
                                USE_SYSTEM_OPENCL=1 \
                                USE_SYSTEM_UNRAR=1  \
                                USE_SYSTEM_ZLIB=1   \
                                USE_SYSTEM_XXHASH=1 \
                                VERSION_PURE=#{version}",
                    path: inSourceBuildPath)
    end
    
    def prepareInstallation
        super

        runMakeCommand( arguments:  "PREFIX=/usr            \
                                SHARED=1                \
                                PRODUCTION=1            \
                                ENABLE_BRAIN=1          \
                                USE_SYSTEM_LZMA=0       \
                                USE_SYSTEM_OPENCL=1     \
                                USE_SYSTEM_UNRAR=1      \
                                USE_SYSTEM_ZLIB=1       \
                                USE_SYSTEM_XXHASH=1     \
                                VERSION_PURE=#{version} \
                                DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
