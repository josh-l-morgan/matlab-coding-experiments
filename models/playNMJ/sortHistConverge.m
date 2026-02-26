

axNum = 5;

synNum = 50;
reps = 1000;

trackSort = zeros(axNum,axNum);

for r = 1:reps
%disp(sprintf('%d of %d',r,reps))
    
hits(1:synNum,1) = ceil(rand(synNum,1)*axNum);
hits(1:synNum,2) = ceil(rand(synNum,1)*axNum);

binAx = 1:axNum;
for a = 1:axNum
   isAx = sum(hits ==a,2);
   
   sumAx = sum(hits,2) - a;
   vals = sumAx(isAx>0);
   con(a,:) = hist(vals,binAx);
    
end

for a = 1:axNum
   sortCon(a,:) = sort(con(a,:)/sum(con(a,:)),'descend');    
end
    



%%
scaleAx = (axNum:-1:1).^10 - (1:axNum).^10;
scaleSort = repmat(scaleAx,[axNum 1]);

histVal = sum((sortCon.*scaleSort),2);
[sortHist histIDX] = sort(histVal,'descend');
doubleSort = sortCon(histIDX,:);

trackSort = trackSort+doubleSort;

end
trackSort = trackSort/reps;

%%
for a = 1:axNum;
    
   subplot(axNum,1,a)
   bar(trackSort(a,:))
    
end

