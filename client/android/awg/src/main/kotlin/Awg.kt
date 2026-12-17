package org.amnezia.vpn.protocol.awg

import org.amnezia.vpn.protocol.BadConfigException
import org.amnezia.vpn.protocol.wireguard.Wireguard
import org.amnezia.vpn.protocol.wireguard.WireguardConfig
import org.json.JSONObject

class Awg : Wireguard() {

    override fun parseConfig(config: JSONObject): WireguardConfig {
        val configData = config.getJSONObject("awg_config_data")
        val vexelWg = if (configData.has("VexelWG")) {
            if (configData.optString("VexelWG") != "1") {
                throw BadConfigException("Unsupported VexelWG version")
            }
            true
        } else {
            false
        }
        return WireguardConfig.build {
            setUseProtocolExtension(true)
            setVexelWg(vexelWg)
            configExtensionParameters(configData)
            configWireguard(config, configData)
            configSplitTunneling(config)
            configAppSplitTunneling(config)
        }
    }
}
