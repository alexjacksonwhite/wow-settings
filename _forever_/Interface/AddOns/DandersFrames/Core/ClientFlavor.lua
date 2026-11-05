local addonName, DF = ...



















local iface = select(4, GetBuildInfo())
if type(iface) ~= "number" then iface = 0 end

DF.CLIENT_INTERFACE = iface
DF.IS_FOREVER       = iface >= 16000 and iface < 20000
DF.IS_MODERN_ENGINE = DF.IS_FOREVER or iface >= 120100 or iface == 0
DF.CLIENT_FLAVOR    = DF.IS_FOREVER and "forever" or "retail"
