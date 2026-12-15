--!nonstrict
-- Aorus Fan Control Widget for Noctalia (Clean Icon-Only mode)

local STATE_FILE = "/tmp/.aorus_fan_mode_state"

local function getModeInfo(mode)
  local helpText = "\n• Clic Izq / Rueda arriba: Siguiente modo ▶\n• Clic Der / Rueda abajo: Modo anterior ◀\n• Clic Central: Abrir Control Center 🎛️"
  
  if mode == "gaming" then
    return {
      glyph = "device-gamepad-2",
      color = "error",
      tooltip = "Modo: Gaming / Rendimiento 🎮" .. helpText
    }
  elseif mode == "turbo" then
    return {
      glyph = "wind",
      color = "primary",
      tooltip = "Modo: Turbo / 100% 🌪️" .. helpText
    }
  elseif mode == "deepcontrol" then
    return {
      glyph = "adjustments",
      color = "primary",
      tooltip = "Modo: Deep Control (Curva avanzada) 🛠️" .. helpText
    }
  elseif mode == "quiet" then
    return {
      glyph = "leaf",
      color = "tertiary",
      tooltip = "Modo: Silencioso 🔇" .. helpText
    }
  else
    return {
      glyph = "car-fan",
      color = "secondary",
      tooltip = "Modo: Automático / Normal ❄️" .. helpText
    }
  end
end

local function applyMode(mode)
  local info = getModeInfo(mode)
  barWidget.setGlyph(info.glyph)
  barWidget.setGlyphColor(info.color)
  barWidget.setText("")
  barWidget.setTooltip(info.tooltip)
end

local function refresh()
  noctalia.runAsync({"sh", "-c", "cat /etc/aorus-fan/mode_state /tmp/.aorus_fan_mode_state 2>/dev/null | head -n1 || echo normal"}, function(res)
    local mode = "normal"
    if res and res.exitCode == 0 and res.stdout then
      mode = string.gsub(res.stdout, "%s+", "")
    end
    applyMode(mode)
  end)
end

function update()
  noctalia.setUpdateInterval(4000)
  refresh()
end

function onClick()
  noctalia.runAsync({"aorus-fan-toggle", "next"}, function(res)
    refresh()
  end)
end

function onRightClick()
  noctalia.runAsync({"aorus-fan-toggle", "prev"}, function(res)
    refresh()
  end)
end

function onMiddleClick()
  noctalia.runAsync({"aorus-fan-gui"})
end

function onScrollUp()
  noctalia.runAsync({"aorus-fan-toggle", "next"}, function(res)
    refresh()
  end)
end

function onScrollDown()
  noctalia.runAsync({"aorus-fan-toggle", "prev"}, function(res)
    refresh()
  end)
end

function onIpc(event, payload)
  if event == "toggle" or event == "next" or event == "click" then
    onClick()
  elseif event == "prev" or event == "back" then
    onRightClick()
  elseif event == "gui" then
    onMiddleClick()
  elseif event == "refresh" then
    refresh()
  end
end

refresh()
