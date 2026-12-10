-- word-cleanup.lua: fixes what Pandoc leaves behind when it converts a Word file to LaTeX.
--
--   pandoc paper.docx --extract-media=. --lua-filter=word-cleanup.lua -o paper.tex
--
-- 1. Caption numbers: Word puts "Table 1: " / "Figure 1: " in the caption text, so LaTeX
--    would print "Table 1: Table 1: ...". The typed number is removed.
-- 2. Labels: every figure and table gets one (fig:1, tab:1, ... in document order).
-- 3. Cross-references: "Table 1" / "Figure 1" / "Fig. 1" in the text becomes \ref to that label.
-- 4. Image sizes: Word's fixed size in inches becomes width=\linewidth.
--
-- MIT licence (see LICENSE). TheLaTeXLab, https://thelatexlab.com/word-to-latex/

local labels = { fig = {}, tab = {} }
local counts = { fig = 0, tab = 0 }

local NUMBER_PREFIX = {
  fig = { '^Figure$', '^Fig%.?$' },
  tab = { '^Table$' },
}

local function is_word(s, patterns)
  for _, p in ipairs(patterns) do
    if s:match(p) then return true end
  end
  return false
end

-- Removes "Table 1:" / "Figure 2." / "Fig. 3 -" from the start of a caption's inlines.
local function strip_number(inlines, kind)
  local first, second = inlines[1], inlines[3]
  if not (first and first.t == 'Str' and inlines[2] and inlines[2].t == 'Space'
          and second and second.t == 'Str') then
    return inlines, nil
  end
  if not is_word(first.text, NUMBER_PREFIX[kind]) then return inlines, nil end
  local n = second.text:match('^(%d+)[:.%-]?$')
  if not n then return inlines, nil end
  local rest = pandoc.List()
  local i = 4
  while inlines[i] and (inlines[i].t == 'Space' or (inlines[i].t == 'Str' and inlines[i].text:match('^[:.%-–]$'))) do
    i = i + 1
  end
  for j = i, #inlines do rest:insert(inlines[j]) end
  return rest, n
end

local function fix_caption(caption, kind)
  local number
  for _, block in ipairs(caption.long) do
    if block.content then
      local stripped, n = strip_number(block.content, kind)
      if n then
        block.content = stripped
        number = n
      end
      break
    end
  end
  return number
end

local function name_it(el, kind, number)
  counts[kind] = counts[kind] + 1
  if el.identifier == '' then
    el.identifier = kind .. ':' .. (number or counts[kind])
  end
  if number then labels[kind][number] = el.identifier end
end

-- First pass: captions, labels and image sizes.
local first = {
  Figure = function(el)
    name_it(el, 'fig', fix_caption(el.caption, 'fig'))
    return el
  end,
  Table = function(el)
    name_it(el, 'tab', fix_caption(el.caption, 'tab'))
    return el
  end,
  Image = function(el)
    el.attributes.width = '100%'
    el.attributes.height = nil
    return el
  end,
}

-- Second pass: "Table 1" in the text becomes Table~\ref{tab:1}.
local function link_refs(inlines)
  local out = pandoc.List()
  local i = 1
  while i <= #inlines do
    local a, sp, b = inlines[i], inlines[i + 1], inlines[i + 2]
    local kind = nil
    if a and a.t == 'Str' and sp and sp.t == 'Space' and b and b.t == 'Str' then
      if is_word(a.text, NUMBER_PREFIX.tab) then kind = 'tab'
      elseif is_word(a.text, NUMBER_PREFIX.fig) then kind = 'fig' end
    end
    local n, tail = nil, nil
    if kind then n, tail = b.text:match('^(%d+)(%p*)$') end
    if kind and n and labels[kind][n] then
      out:insert(pandoc.Str(a.text))
      out:insert(pandoc.RawInline('latex', '~\\ref{' .. labels[kind][n] .. '}'))
      if tail ~= '' then out:insert(pandoc.Str(tail)) end
      i = i + 3
    else
      out:insert(a)
      i = i + 1
    end
  end
  return out
end

local second = {
  Para = function(el) el.content = link_refs(el.content); return el end,
  Plain = function(el) el.content = link_refs(el.content); return el end,
}

return { first, second }
