if exists('g:loaded_templates')
	finish
endif
let g:loaded_templates = 1

let s:dir = expand('~/.vim/templates')

" Insert a template at the top of the buffer
function! s:ReadTemplate(name) abort
	let l:was_empty = line('$') == 1 && empty(getline(1))
	execute '0read ' . fnameescape(s:dir . '/' . a:name)
	if l:was_empty
		silent $delete _
	endif
	normal! gg
endfunction

function! TemplateComplete(A, L, P)
	return map(globpath(s:dir, a:A . '*', 0, 1),
		\ 'fnamemodify(v:val, ":t")')
endfunction

"Toggle the current buffer's file executable status
function! ToggleExecutable()
	let l:file = expand('%:p')
	if empty(l:file)
		echohl ErrorMsg | echo "Buffer has no name, cannot save" | echohl None
		return
	endif
	if &modified
		write
	endif
	let l:flag = executable(l:file) ? '-x' : '+x'
	let l:output = system('chmod -v ' . l:flag . ' ' . shellescape(l:file))
	if v:shell_error
		echohl ErrorMsg
	else
		echohl WarningMsg
	endif
	echo trim(l:output)
	echohl None
endfunction

" Make <Tab> on the command line append a space after completing :Template
set wildcharm=<C-z>
function! s:CmdTab() abort
	if getcmdtype() ==# ':'
		let l:line = getcmdline()
		if l:line =~# '^\s*\a\w*$'
			if getcompletion(l:line, 'cmdline') ==# ['Template']
				return "\<C-z> "
			endif
		endif
	endif
	return "\<C-z>"
endfunction
cnoremap <expr> <Tab> <SID>CmdTab()

command! -nargs=1 -complete=customlist,TemplateComplete Template
	\ call s:ReadTemplate(<q-args>)
command! ToggleExecutable call ToggleExecutable()
nnoremap <silent> <leader>k :call ToggleExecutable()<cr>
