class Target < ISM::Software

    def prepare
        @buildDirectory = true
        super
    end

    def configure
        super

        runMesonCommand(arguments:  "setup --wrap-mode=nofallback                                                          \
                                    --reconfigure                                                   \
                                    #{@buildDirectoryNames["MainBuild"]}                            \
                                    --prefix=/usr                                                   \
                                    --buildtype=release                                             \
                                    -Dlddtree_implementation=sh                                     \
                                    -Duse_libcap=#{option(name: "Libcap") ? "enabled" : "disabled"}       \
                                    -Duse_seccomp=#{option(name: "Libseccomp") ? "true" : "false"}        \
                                    -Dtests=false                                                   \
                                    -Duse_fuzzing=false",
                        path:       sourcePath)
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
    end

end
