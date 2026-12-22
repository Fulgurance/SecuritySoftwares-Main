class Target < ISM::PackagedSoftware

    def prepareInstallation
        if option(name: "Openrc")
            prepareOpenrcServiceInstallation(   path:   "#{workPath}/Nessusd-Init.d",
                                                name:   "nessusd")
        end

        super
    end

    def deploy
        super

        if autoDeployServices
            if option(name: "Openrc")
                runRcUpdateCommand(arguments: "add nessusd default")
            end
        end
    end

end
