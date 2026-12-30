" Normal mode only. Space is the leader.
" CodeMirror consumes Space and s immediately. Use virtual prefixes
" so multi-key mappings win over those built-in single-key actions.
nmap <Space> <F13>
nmap s <F14>
exmap vfind obcommand switcher:open
exmap vgrep obcommand global-search:open
exmap vfiles obcommand app:toggle-left-sidebar
exmap vnote obcommand file-explorer:new-file
exmap vtemplate obcommand insert-template
exmap vurl obcommand workspace:copy-url
exmap vpath obcommand workspace:copy-full-path
exmap vpreview obcommand markdown:toggle-preview
exmap vcomment obcommand editor:toggle-comments
exmap vclose obcommand workspace:close
nmap <F13>ff :vfind<CR>
nmap <F13>fg :vgrep<CR>
nmap <F13>e :vfiles<CR>
nmap <F13>nn :vnote<CR>
nmap <F13>nt :vtemplate<CR>
nmap <F13>it :vtemplate<CR>
nmap <F13>yl :vurl<CR>
nmap <F13>yp :vpath<CR>
nmap <F13>mp :vpreview<CR>
nmap <F13>bd :vclose<CR>
nmap <F13>/ :vcomment<CR>

" Tabs and splits, matching ~/.config/nvim/lua/config/keymaps.lua
exmap vnewtab obcommand workspace:new-tab
exmap vnext obcommand workspace:next-tab
exmap vprev obcommand workspace:previous-tab
exmap vdownsplit obcommand workspace:split-horizontal
exmap vrightsplit obcommand workspace:split-vertical
exmap vleft obcommand editor:focus-left
exmap vdown obcommand editor:focus-bottom
exmap vup obcommand editor:focus-top
exmap vright obcommand editor:focus-right
nmap te :vnewtab<CR>
nmap tc :vclose<CR>
nmap <Tab> :vnext<CR>
nmap <S-Tab> :vprev<CR>
nmap H :vprev<CR>
nmap L :vnext<CR>
nmap <F14>s :vdownsplit<CR>
nmap <F14>v :vrightsplit<CR>
nmap <F14>h :vleft<CR>
nmap <F14>j :vdown<CR>
nmap <F14>k :vup<CR>
nmap <F14>l :vright<CR>
nmap <C-h> :vleft<CR>
nmap <C-j> :vdown<CR>
nmap <C-k> :vup<CR>
nmap <C-l> :vright<CR>

" Keep native half-page movement, then center.
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
