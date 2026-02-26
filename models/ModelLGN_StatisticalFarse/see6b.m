function[sid,good] = see6b(ind,fsize);

look = [-1 0 0; 1 0 0; 0 -1 0; 0 1 0; 0 0 -1; 0 0 1;]; 

[y x z] = ind2sub(fsize,ind);
   see(:,1) = look(:,1) + y;
   see(:,2) = look(:,2) + x;
   see(:,3) = look(:,3) + z;
   bad = see<1;
   bad(:,1) = bad(:,1) | see(:,1)>fsize(1);
   bad(:,2) = bad(:,2) | see(:,2)>fsize(2);
   bad(:,3) = bad(:,3) | see(:,3)>fsize(3);
   seen = see;%((sum(bad,2)==0),:);
   seen(bad>0) = 1;
   good = (sum(bad,2)==0);
   sid = sub2ind(fsize,seen(:,1),seen(:,2),seen(:,3));
