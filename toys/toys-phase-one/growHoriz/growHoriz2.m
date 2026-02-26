

fsize=200;
num=30;
reps = 100;
%% Make colors
Col=zeros(num+1,3);
R=rand(num,1);
G=rand(num,1);
B=rand(num,1);
Col(2:num+1,:)=[R G B];
colormap(Col)

%% setup
siz=[fsize fsize];
field=zeros(siz);
merge=zeros(fsize,fsize,3,'uint8');

spos=fix(rand(num,2)*fsize)+1;
field(sub2ind(siz,spos(:,1),spos(:,2)))=1;
[field num]=bwlabeln(field);
field=field+1;



%% dilate
while ~isempty(find(field==1))
SE=strel('disk',3,0);
for i = 2 : num+1
   plane=field==i;
   plane=imdilate(plane,SE);
   field(plane>0)=i;

end
   image(field),pause(.01)


end % reps











