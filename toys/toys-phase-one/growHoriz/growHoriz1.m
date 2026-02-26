colormap colorcube

fsize=200;
num=10;
reps = 10;
%% Make colors
R=round((1:num)'*(256/num));
G=round((num:-1:1)'*(256/num));
B=round(rand(num,1)*256);
Col=[R G B];

%% setup
siz=[fsize fsize num];
field=zeros(siz);
merge=zeros(fsize,fsize,3,'uint8');

spos=fix(rand(num,2)*fsize)+1;
field(sub2ind(siz,spos(:,1),spos(:,2),(1:num)'))=1;

%% dilate
for r = 1: reps
SE=strel('disk',3,0);
for i = 1 : num
   plane=field(:,:,i);
   plane=imdilate(plane,SE);
   field(:,:,i)=plane;
   for c = 1:3
       Get=merge(:,:,c);
       Get(plane>0)=Col(i,c);
       merge(:,:,c)=Get;
   end
   image(merge),pause(.01) 
end



end % reps










