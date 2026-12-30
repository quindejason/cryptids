# patch.py SCRIPTS : further changes for the filming copy, run by tools/stage_copy.sh (EXTRA=this file). Never for the real place.
import sys
d = sys.argv[1]
def fix(f, *r):
    s = open(d + f, encoding='utf8').read()
    for a, b in r:
        assert s.count(a) == 1, (f, s.count(a), a)
        s = s.replace(a, b)
    open(d + f, 'w', encoding='utf8', newline='\n').write(s)
# no name on the screen may say "Bot"
fix('/ServerScriptService/Game/Round.luau',
    ('monster and monster.DisplayName or "Bot"', 'monster and monster.DisplayName or "Rowan"'),
    ('addCryptid(nil, "Bot")', 'addCryptid(nil, "Rowan")'))
# somebody who is directed sprints by the real rules: breath, speed and animation come from Game/Actors
fix('/ServerScriptService/Game/Bots.luau',
    ('\telseif what == "Ability" then\n\t\tCombat.ability(actor)',
     '\telseif what == "Run" or what == "Rest" then\n\t\tactor.sprintHeld = what == "Run"\n\telseif what == "Ability" then\n\t\tCombat.ability(actor)'))
# whoever is directed drops their work: a bot that waits at a task never hears what it is told
fix('/ServerScriptService/Game/Bots.luau',
    ('\tlocal function danger()\n\t\tlocal c = Actors.cryptid()\n',
     '\tlocal function danger()\n\t\tlocal c = Actors.cryptid()\n\t\tif actor.char:GetAttribute("Staged") then\n\t\t\treturn c or true, 0\n\t\tend\n'))
# nobody is taken away into the hunt while waiting
fix('/ServerScriptService/Game/Hunt.luau',
    ('local ok, err = xpcall(begin, debug.traceback, player, side, id, first)', 'local ok, err = true, nil'))
# the jump key, pressed by the film script
fix('/ReplicatedStorage/Client/Vault.luau',
    ('UserInputService.JumpRequest:Connect(press)', 'workspace:GetAttributeChangedSignal("PressVault"):Connect(press)\nUserInputService.JumpRequest:Connect(press)'))
