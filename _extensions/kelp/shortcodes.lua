-- Date and time of rendering
return {
  ['current_year'] = function()
    return os.date("%Y")
  end,
  ['current_date'] = function()
    return os.date("%d-%m-%Y")
  end,
  ['current_time'] = function()
    return os.date("%H:%M:%S")
  end
}
