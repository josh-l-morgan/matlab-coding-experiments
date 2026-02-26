clear all

for i = 1 : 10000
    res(i) = i^2;
    resS = num2str(res(i));
    firstR(i) = str2num(resS(1));
end

resS
histF = hist(firstR,1:1:9);
bar(histF)
propOnes = histF(1)/length(firstR) 