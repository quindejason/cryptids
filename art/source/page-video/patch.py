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
# the jump key, pressed by the film script
fix('/ReplicatedStorage/Client/Vault.luau',
    ('UserInputService.JumpRequest:Connect(press)', 'workspace:GetAttributeChangedSignal("PressVault"):Connect(press)\nUserInputService.JumpRequest:Connect(press)'))
