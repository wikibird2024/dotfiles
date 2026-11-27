local M = {}

-- SystemVerilog lint and navigation. Not in Mason: the binary lives on the data
-- HDD and is linked into ~/.local/bin (lsp/init.lua skips it when missing).
function M.setup(capabilities)
	vim.lsp.config("verible", {
		capabilities = capabilities,
		filetypes    = { "systemverilog", "verilog" },
		-- Verible both pushes diagnostics and answers pull requests, so nvim would
		-- list every error twice. Keep the push only.
		on_init      = function(client)
			client.server_capabilities.diagnosticProvider = nil
		end,
	})
end

return M
