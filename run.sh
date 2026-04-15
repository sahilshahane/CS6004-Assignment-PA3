
rm -rf testcases/*/*.class
rm -rf *.class
rm -rf sootOutput

javac -cp .:./lib/soot.jar PA3.java
javac testcases/$1/Test.java

java -cp .:./lib/soot.jar PA3 $1
