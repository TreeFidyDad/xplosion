--[[
* ImGui Compatibility Layer for XPlosion (Ashita v4beta main <-> Ashita 4.3)
*
* Ashita 4.3 (Interface Version 4.30 / Dear ImGui 1.90+) renamed several ImGui
* symbols that XPlosion's HXUI-derived rendering code relies on. On 4.3 the OLD
* names are nil, which breaks the EXP bar's rounded-corner drawing and the
* settings child window:
*
*   - ImDrawCornerFlags_*  ->  ImDrawFlags_RoundCorners*   (different VALUES too:
*        old None == 0, new RoundCornersNone == 1<<4, so a plain alias is required)
*   - BeginChild(id, size, <bool border>)  ->  3rd arg is now ImGuiChildFlags,
*        a bool no longer implicitly converts (sol throws "no matching function")
*   - ImGuiCol_Tab* renamed (TabActive -> TabSelected, etc.) -- future-proofing
*
* This module is idempotent and self-contained (no dependency on any other
* addon). require it ONCE, early, after require('imgui') and before the first
* rendered frame. Auto-detects 4.3; override with the global
* _XPLOSION_USE_ASHITA_4_3 = true/false if ever needed.
]]--

-- Idempotency guard: return the cached result if already loaded this session.
local existing = rawget(_G, '_XPLOSION_IMGUI_COMPAT');
if (existing ~= nil) then
    return existing;
end

local imgui = require('imgui');

-- Preserve the genuine BeginChild exactly once.
local orig_imgui_BeginChild = imgui.BeginChild;

-- Auto-detect 4.3 vs main. ImGuiChildFlags_Borders exists only on 4.3.
local use43 = rawget(_G, '_XPLOSION_USE_ASHITA_4_3');
if (use43 == nil) then
    use43 = (ImGuiChildFlags_Borders ~= nil);
end

----------------------------------------------------------------------
-- ImDrawCornerFlags_* <-> ImDrawFlags_RoundCorners*
--   Code keeps using the old ImDrawCornerFlags_* names on both branches;
--   on 4.3 we point them at the new RoundCorners* values.
----------------------------------------------------------------------
if (ImDrawFlags_RoundCornersAll ~= nil) then
    -- 4.3: new names exist -> alias old names to the correct new values.
    ImDrawCornerFlags_None     = ImDrawFlags_RoundCornersNone;
    ImDrawCornerFlags_TopLeft  = ImDrawFlags_RoundCornersTopLeft;
    ImDrawCornerFlags_TopRight = ImDrawFlags_RoundCornersTopRight;
    ImDrawCornerFlags_BotLeft  = ImDrawFlags_RoundCornersBottomLeft;
    ImDrawCornerFlags_BotRight = ImDrawFlags_RoundCornersBottomRight;
    ImDrawCornerFlags_Top      = ImDrawFlags_RoundCornersTop;
    ImDrawCornerFlags_Bot      = ImDrawFlags_RoundCornersBottom;
    ImDrawCornerFlags_Left     = ImDrawFlags_RoundCornersLeft;
    ImDrawCornerFlags_Right    = ImDrawFlags_RoundCornersRight;
    ImDrawCornerFlags_All      = ImDrawFlags_RoundCornersAll;
end
-- On main the ImDrawCornerFlags_* already exist natively -> nothing to do.

if (use43) then
    ------------------------------------------------------------------
    -- 4.3 branch fixes
    ------------------------------------------------------------------
    -- Tab color constants renamed in ImGui 1.90+. XPlosion doesn't style
    -- tabs today, but alias them so any future/borrowed HXUI code is safe.
    ImGuiCol_Tab        = ImGuiCol_Tab or ImGuiCol_Header or 0;
    ImGuiCol_TabHovered = ImGuiCol_TabHovered or ImGuiCol_HeaderHovered or 0;
    ImGuiCol_TabActive  = ImGuiCol_HeaderActive or 0;
    ImGuiCol_TabUnfocused = ImGuiCol_Header or 0;
    ImGuiCol_TabUnfocusedActive = ImGuiCol_HeaderActive or 0;
    if (ImGuiCol_TabSelected ~= nil) then
        ImGuiCol_TabActive          = ImGuiCol_TabSelected;
        ImGuiCol_TabUnfocused       = ImGuiCol_TabDimmed;
        ImGuiCol_TabUnfocusedActive = ImGuiCol_TabDimmedSelected;
    end

    -- BeginChild: convert a boolean 3rd arg (old "border") into ImGuiChildFlags.
    imgui.BeginChild = function(id, size, cflags, wflags)
        if (cflags == true) then
            cflags = ImGuiChildFlags_Borders;
        elseif (cflags == false) then
            cflags = ImGuiChildFlags_None;
        end
        return orig_imgui_BeginChild(id, size, cflags, wflags);
    end
else
    ------------------------------------------------------------------
    -- main branch: keep 4.3-style code working here too
    ------------------------------------------------------------------
    if (ImGuiWindowFlags_NoDocking == nil) then
        ImGuiWindowFlags_NoDocking = 0;
    end

    -- Guard tab constants so nil never reaches PushStyleColor.
    ImGuiCol_Tab        = ImGuiCol_Tab or ImGuiCol_Header or 0;
    ImGuiCol_TabHovered = ImGuiCol_TabHovered or ImGuiCol_HeaderHovered or 0;
    ImGuiCol_TabActive  = ImGuiCol_TabActive or ImGuiCol_HeaderActive or 0;
    ImGuiCol_TabUnfocused = ImGuiCol_TabUnfocused or ImGuiCol_Header or 0;
    ImGuiCol_TabUnfocusedActive = ImGuiCol_TabUnfocusedActive or ImGuiCol_HeaderActive or 0;

    -- BeginDisabled/EndDisabled polyfill (native on 4.3, missing on old main).
    if (imgui.BeginDisabled == nil) then
        imgui.BeginDisabled = function(disabled)
            local a = imgui.GetStyle().Alpha;
            imgui.PushStyleVar(ImGuiStyleVar_Alpha, (disabled == false) and a or (a * 0.5));
        end
        imgui.EndDisabled = function()
            imgui.PopStyleVar();
        end
    end

    -- BeginChild: same bool->flags normalization on main.
    imgui.BeginChild = function(id, size, cflags, wflags)
        return orig_imgui_BeginChild(id, size, (cflags == true) and ImGuiChildFlags_Borders or (cflags == false and ImGuiChildFlags_None or cflags), wflags);
    end
end

local info = {
    version = '1.0.0',
    mode = use43 and '4.3' or 'main',
    description = 'XPlosion ImGui compatibility layer (Ashita v4beta main / 4.3)'
};

_G._XPLOSION_IMGUI_COMPAT = info;
return info;
