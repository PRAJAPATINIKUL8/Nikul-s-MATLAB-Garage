function checkCoolingDiagnostics()
% Regression checks for the two deterministic cooling scenarios.
% Nikul Prajapati , M.Sc. Electrical Engineering and Information Technology (Automation), TH Deggendorf.
expectedDelays = [6 6 6; 8 13 8];
expectedMatches = [337 326];
for runIndex = 1:2
    stress = runIndex == 2;
    [D,S] = NikulCoolingDiagnostics(false,stress);
    assert(isequal(D.Time_s,(0:360)'), 'Unexpected sample times.');
    matches = nnz(D.Injected == D.Detected);
    assert(matches == expectedMatches(runIndex), 'Unexpected label count.');
    assert(abs(S.accuracy_pct - 100*matches/height(D)) < 1e-9);
    assert(S.falseStarts == 0, 'Unexpected false alarm start.');
    for code = 1:3
        first = find(D.Injected == code,1);
        alarm = find(D.Injected == code & D.Detected == code,1);
        assert(~isempty(alarm), 'Missed fault %d.', code);
        delay = D.Time_s(alarm) - D.Time_s(first);
        assert(delay == expectedDelays(runIndex,code), 'Unexpected delay for fault %d.',code);
    end
    assert(S.maxDelay_s == max(expectedDelays(runIndex,:)));
    fprintf('Passed (stress = %d): %d/%d matching labels, longest delay %g s.\n', ...
        stress,matches,height(D),S.maxDelay_s);
end
end
