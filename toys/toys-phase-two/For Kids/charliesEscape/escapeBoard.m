function[] = escapeBoard(board,playPos)


%%
playCol = [
    1 0 0;
    0 1 0;
    0 0 1;
    1 1 0;
    1 0 1;
    0 1 1] * 300;

playColid = {'r','g','b','c','m','y'};

showBoard = repmat(board,[1 1 3])*20;
image(uint8(flipdim(showBoard,1)))
hold on
for p = 1:size(playPos,1)
%    showBoard(playPos(p,1),playPos(p,2),:) = ...
%     showBoard(playPos(p,1),playPos(p,2),:) + permute(playCol(p,:), [ 1 3 2]);
    scatter(playPos(p,2),9-playPos(p,1)+rand*.5-.25,200,playColid{p},'filled')
end

showBoard = uint8(showBoard);



pause(.3)
