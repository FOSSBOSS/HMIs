#!/bin/bash
echo "## Pictures" >> readme.md
for i in imgs/*
do 
echo "<img src=\"$i\"><br>" >> readme.md
done
