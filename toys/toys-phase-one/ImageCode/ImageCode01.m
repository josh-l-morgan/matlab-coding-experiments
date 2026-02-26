%% read tif. add script. decode. 
'start'
colormap gray
clear pos code

message='this is the first code: 1234567890-=qwertyuiop[]asdfghjklzxcvbnm,./QWERTYUIOPPP[]!@#$%^&*())_+ZXCVBNM<>?ASDFGHJKL:"|'
nmessage=double(message)
smessage=size(message,2);



pic=imread('marble.jpg');
cpic=pic;
[sy,sx]=size(pic);
spic=sy*sx;
sat=max(max(pic)); %find brightest point.

%%  make list of positions
stp=0;i=1;pos=0;
while stp==0;
    npos=fix(rand*spic)+1,
    p=find(pos==npos);
    if isempty(p), if pic(npos)<sat-130;pos(i)=npos;i=i+1;end,end
    if i>smessage,stp=1;end
end
pos=sort(pos);

%% add asci to positions
for i = 1:size(pos,2)
    cpic(pos(i))=pic(pos(i))+nmessage(i);
end

%% print images
subplot(1,2,1)
image(pic/4)
subplot(1,2,2)
image(cpic/4)

difpic=cpic-pic;
cpos=find(difpic>0);
code=difpic(cpos);
code=code';
charcode=char(code)





'stop'