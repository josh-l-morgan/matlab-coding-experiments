function[dist] = blockProx(pos,cr)


num = size(pos,1);

%cr = 400; 
pos1 = round(pos/cr)*cr;
minPos = min(pos1(:));
pos2 = pos1 - minPos + 1;
maxPos2 = max(pos2,[],1);
ind = sub2ind(maxPos2,pos2(:,1),pos2(:,2),pos2(:,3));
uind = unique(ind);
[y x z] = ind2sub(maxPos2,uind);
pos3 = [y x z] -1 + minPos;
% 
% scatter3(pos(:,1),pos(:,2),pos(:,3),100,'.','k')
% hold on
% scatter3(pos3(:,1),pos3(:,2),pos3(:,3),300,'.','r')
% hold off


 yDif = pos(:,1)-pos3(:,1)';
 xDif = pos(:,2)-pos3(:,2)';
 zDif = pos(:,3)-pos3(:,3)';
%dist3 = sqrt(yDif.^2 + xDif.^2 + zDif.^2);
 dist3 = max(abs(cat(3,yDif, xDif, zDif)),[],3);
 close = dist3<cr;

 %[a b] = find(dist3<cr);
 
 prox = [];
 dist = zeros(num);
 for i = 1:size(close,2);
     hit = find(close(:,i));
     
     
%      scatter3(pos(:,1),pos(:,2),pos(:,3),100,'.','k')
%      hold on
%      scatter3(pos3(:,1),pos3(:,2),pos3(:,3),300,'.','r')
%      scatter3(pos(hit,1),pos(hit,2),pos(hit,3),300,'.','g')
%      hold off
%      pause
%      
     
     yDif = pos(hit,1)-pos(hit,1)';
     xDif = pos(hit,2)-pos(hit,2)';
     zDif = pos(hit,3)-pos(hit,3)';
     distSub = sqrt(yDif.^2 + xDif.^2 + zDif.^2);
     dist(hit,hit) = distSub;
     
     %
     %      linked = a(b==b(i));
     %     if length(linked)>1
     %     linkedIn = nchoosek(linked,2);
     %     %prox = cat(1,prox,linkedIn);
     %     end
 end
 
 
 
 
 
 
 
 
 
 
 
 
 