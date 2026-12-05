# Day 4: Lua

### Used before: Yes (kind of...)

---

### Thoughts

Okay, like many others who use Neovim or Hyprland, I've *used* Lua. Meaning I have edited some lines of Lua to adjust my config. However, I've never actually written my own program with Lua... So, I can't say I have *never* used Lua, but this essentially was my first time writing a Lua program.

With that, I am going to come out and say that I don't like this language very much. You could say that it was today's problem, which I think is pretty tricky, but for me it's some of the semantics with regard to `tables`. I am not a massive fan of the fact that there is no dedicated array type, and that to represent a sequence you must use what is essentially an abstraction over multiple other data structures (`table`). Somehow, that's coupled with there being no set data structure? This mostly gets weird in my opinion when you want to use this data struct as a hashmap. 

Example: If you want a hashmap where the key is let's say a `char`, you then run into the limitation of there not being a built-in way to retrieve the number of entries? Contrastive example: a table where you read in a bunch of chars (kind of like an array) uses consecutive int keys. You can then get the size via `#map_of_char_vals`, but you couldn't do that in the first example like `#map_where_char_is_key`, because Lua's length isn't designed around the total number of entries.

Today's problem was also particularly challenging for me, so maybe this isn't a fair take on Lua. However, for a general-purpose project, if I am already choosing a higher level interpreted language over something like C/Rust/Zig/etc., I struggle to see why I would choose this over python? At least for me, when I choose one of these languages, it's usually for quick iteration or a PoC. 

Maybe solving AoC problems is not a good fit for Lua and it has a specific use-case where it shines that I am just unaware of. I'm always open to being wrong so tell me if I am. Maybe I'll do some digging into where it is great. Perhaps the types of programming projects I enjoy also just don't align with what Lua is good at. Maybe I just have a skill issue (very possible). Ultimately I am still happy I picked it because I will be using it more with neovim and hyprland.

---
