function[bads] = checkPots(pField)

allPots = find(pField>0);
bads = sum(allPots ~= pField(pField(allPots)))