-- Cull: Trading Post tweaks
-- Keeps the preview animation checkboxes unchecked. Blizzard re-checks both on
-- every product selection (PerksProgramFooterFrameMixin:UpdateTransmogControls
-- and :UpdateMountControls) and the state is never saved.

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, _, addon)
  if addon ~= "Blizzard_PerksProgram" then return end

  local footer = PerksProgramFrame and PerksProgramFrame.FooterFrame
  if not footer then return end

  -- Hook the widget instance, not PerksProgramCheckboxMixin: the mixin is copied
  -- into each frame at load, so a hook on the mixin table never fires.
  -- Click() rather than SetChecked(false) so Blizzard's OnClick runs and the
  -- model scene actually stops the animation.
  if footer.ToggleAttackAnimation then
    hooksecurefunc(footer.ToggleAttackAnimation, "SetChecked", function(self)
      if self:GetChecked() then self:Click() end
    end)
  end

  if footer.ToggleMountSpecial then
    hooksecurefunc(footer.ToggleMountSpecial, "SetChecked", function(self)
      if self:GetChecked() then
        self:Click()
        -- The click alone leaves the mount mid-flourish; re-assert this frame
        -- and the next so the scene settles on the idle animation.
        PerksProgramFrame:SetMountSpecialPreviewOnClick(false)
        RunNextFrame(function() PerksProgramFrame:SetMountSpecialPreviewOnClick(false) end)
      end
    end)
  end

  f:UnregisterEvent("ADDON_LOADED")
end)

table.insert(CullFeatures, {
  module = "Trading Post",
  label = "Combat Animation",
  description = "Unchecks \"Combat Animation\" on transmog previews",
})
table.insert(CullFeatures, {
  module = "Trading Post",
  label = "Mount Special Animation",
  description = "Unchecks \"Mount Special Animation\" on mount previews",
})
-- GENERATED, edit src/modules/trading-post.lua
