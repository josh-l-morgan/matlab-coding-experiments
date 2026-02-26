

con = randn(33,1)*5+100;
nocon = abs(randn(66,1) *3);
allcon = [con; nocon];
histCon = hist(allcon,[0:5:150]);
bar(histCon)
