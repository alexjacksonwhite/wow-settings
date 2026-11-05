local addonName, DF = ...







DF.TextDesigner = DF.TextDesigner or {}







function DF.TextDesigner:EnsureDB(db)
    if not db then return end
    db.textDesigner = db.textDesigner or {}
    db.textDesigner.enabled = db.textDesigner.enabled
    if db.textDesigner.enabled == nil then db.textDesigner.enabled = false end




    if db.textDesigner.hideLegacyText == nil then db.textDesigner.hideLegacyText = false end
    db.textDesigner.nextElementID = db.textDesigner.nextElementID or 1
    db.textDesigner.elements = db.textDesigner.elements or {}
    db.textDesigner.previewScale = db.textDesigner.previewScale or 1.0
    db.textDesigner.globalDefaults = db.textDesigner.globalDefaults or {
        font = "DF Roboto SemiBold",
        fontSize = 10,
        color = {r = 1, g = 1, b = 1, a = 1},
        outline = "SHADOW;NONE",
        useClassColor = false,
    }
    return db.textDesigner
end





