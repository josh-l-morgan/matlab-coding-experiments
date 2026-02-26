%% read tif. add script. decode. 
'start'
colormap gray
clear pos code charcode

message='Coded images: Digital images provide an appealing method of transmitting hidden messages because of their large information capacity and their innocuous appearance.  Millions of websites make billions of images publicly available every day.  A typical images is likely to be a string of a couple thousand 8bit numbers.  A high quality image might consist of more than a million 16bit numbers.   That leaves plenty of space to slip in messages without noticeable altering the appearance of an image.  Decoder Images: One way of encoding information is simply to add it randomly to one image such that decoding requires the subtraction of the first image from the second image. This method basically breaks the message into to parts, each of which, on its own, being meaningless.  If done correctly the message is unbreakable because there is no code to be broken, only a randomized key.  If done poorly deviations from normal image properties such as hot pixels where things should be out of focus or compression blurred could be extracted with filters (laplacian would be a good first pass) and decoded.  The fact that each message requires the delivery of multiple images is both an disadvantage and advantage.  Delivering multiple images is more complicated and increases the probability of discovery.   However, because there is no usable information without all of the coded images (and any number can be used) all images must be intercepted in order for the message to be decoded.  The probability of someone reading your message therefore decreases exponentially as the number of component images increases (ProbabilityIntercept^NumComponentImages). One of the really interesting things about this method of coding is that while the code itself is unbreakable without all the components, the delivery of these components is a breakable code. The receiver must always have some ordered information by which to obtain the components. There must always be some first rule by which communication is initiated.  At this level, the distinction between code breaking and detective work disappears. Encrypting:  Information can also be encrypted within a single image in order to be accessible with a more universal key. This encryption can take the form of traditional numeric transforms integrated into an image file.  Alternatively, properties more specific to the individual image might be used. For instance, the message might be restricted to particular spatial or spectral frequency domains of the image. -soma37'
nmessage=double(message);
smessage=size(message,2);



pic=imread('eye8.jpg');
cpic=pic;
 
[sy,sx]=size(pic);
spic=sy*sx;
sat=max(max(max(pic))); %find brightest point.
sat=double(sat);

%%  make list of positions
stp=0;i=1;pos=0;
while stp==0;
    npos=fix(rand*spic)+1;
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
image(pic*(70/sat))
subplot(1,2,2)
image(cpic*(70/sat))

%%decode image
difpic=cpic-pic;
cpos=find(difpic>0);
code=difpic(cpos);
code=code';
charcode=char(code)

imwrite(cpic,'cpic.jpg')



'stop'