function[s e n] = makeReserves(s,e,n,reserveNum)


oldNum = s.num;
newNum = oldNum + reserveNum;
s.num = newNum;
s.pos(oldNum+1:newNum,:) = repmat([e.Ysize e.Xsize e.Zsize] * -1,[reserveNum 1]);
s.vec(oldNum + 1:newNum,:) = repmat([0 0 0],[reserveNum 1]);
s.type(oldNum+1:newNum) = 0;
s.canCon(newNum, newNum) = 0;
s.canAttract(newNum, newNum) = 0;
s.canMove(newNum,1) = 0;
s.con(newNum, newNum) = 0;
s.wall = repmat([e.Ysize e.Xsize e.Zsize],[newNum 1]);
s.maskDirCon = zeros(s.num,s.num);
s.origin(newNum,1) = 0;

for y = 1:s.num,for x = 1:s.num,if y<x, s.maskDirCon(y,x) = 1; end,end,end
s.readyCon(newNum) = 0;


 if n.maxEdges
        histE = hist(s.edges(:),1:s.num);
        tooMany = histE > (n.maxEdges);
        edgeNum = histE(s.edges) - n.maxEdges;
        edgeNum(edgeNum<0) = 0;
        dangerEdge = sum(edgeNum,2);
        s.tooManyMat = repmat(tooMany,[s.num 1]) | repmat(tooMany',[1 s.num]);
 else
     s.tooManyMat = zeros(s.num);
 end