-- UIAssets: image IDs for the Living Reef UI (v2). Coral photos are public-domain images (Wikimedia Commons); credits in the vault.
local A={}
A.BookColour="rbxassetid://105411939040644" -- 5x5 atlas, 204px tiles, Book order 1..20 (full colour)
A.BookGrey="rbxassetid://76679613716980"    -- same layout, grey (not unlocked yet)
A.BookFuture="rbxassetid://77510374182695"  -- 25 grey uncharted corals for pages 2+
A.UI="rbxassetid://108474943149359"         -- backdrop + glow/ring/glass/shaft sprites
A.Icons="rbxassetid://110578335633124"      -- HUD line icons (128px cells) + semicircle gauge arc at (0,256,512,256)
A.Rect={
	backdrop={Vector2.new(0,0),Vector2.new(1024,640)},
	glow={Vector2.new(0,640),Vector2.new(256,256)},
	ring={Vector2.new(256,640),Vector2.new(256,256)},
	glass={Vector2.new(512,640),Vector2.new(256,256)},
	shaft={Vector2.new(768,640),Vector2.new(256,256)},
}
return A
