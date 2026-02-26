%%decoder
clear difpic cpic pic cpos code charcode
pic=imread('eye.png');
cpic=imread('cpic.png');

%%decode image
difpic=cpic-pic;
cpos=find(difpic>0);
code=difpic(cpos);
code=code';
charcode=char(code)