// Copyright (c) 2013 Michael Prummer. MIT License.
//  Levels.m
#import "Levels.h"

@implementation Levels

/**
 * Generate
 * Level Content
 * */
+ (void) getLevel:(int) level withModel:(Model*) m {
    // Default Settings
    m.isSwitchPosInLevelMode = NO;
    m.isWintypeDestroyObstacles = NO;
    m.isWinTypeCollectStars = NO;
    m.collectedStarsAchieved = 0;
    
    switch (level) {
        case 1: // Single square obstacle in the center
        {
            [m spawnGravityFieldAtPosition:[m getScreenCenterPoint:m.sizes.portalDefaultSize]];
       }
            break;
        case 2: // Four blocks arranged in a square
        {
            int obsWidth = 60;
            int obsHeight = obsWidth;
            int obsXMod = obsWidth;
            int obsYMod = obsWidth;
            
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth] - obsXMod, [m getScreenCenterForHeight:obsHeight] - obsYMod , obsWidth,obsHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth] - obsXMod, [m getScreenCenterForHeight:obsHeight] + obsYMod, obsWidth,obsHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth] + obsXMod, [m getScreenCenterForHeight:obsHeight] - obsYMod, obsWidth,obsHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth] + obsXMod, [m getScreenCenterForHeight:obsHeight] + obsYMod, obsWidth,obsHeight)];
            
            
        } break;
        case 3: // DONE
        {
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeWithColor;
            m.destroyObsColorType = kColorOrange;
            //---
            float bigObsWidth = 30;
            float bigObsHeight = 50;
            float padW = 30;
            float padH = m.sizes.fieldHeight/5;
            int obslifes = 1;
            
            
            // Small destructable pyramid
            //row 1, top
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] - padW * 2,0, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] - 0,0, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] + padW * 2,0, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            //row 2
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] - padW, padH, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] + padW, padH, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            // row 3, center
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] - 0,padH *2, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            // row 4
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] - padW, padH *3, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] + padW, padH *3, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            //row 5 bottom
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] - padW*2, padH *4, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] - 0 ,padH *4, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
            [m spawnObstacleDestructible: CGRectMake([m getScreenCenterForWidth:bigObsWidth] + padW*2, padH *4, bigObsWidth, bigObsHeight) withColorType: kColorOrange andLifes:obslifes];
        }   break;
            
        case 4: // Mixed colours 3x3
        {
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeAll;
            
            int obsNum = 3;
            int obsWidth = 25;
            int obsPaddingW = 120-obsNum*20;
            int obsPaddingH = 120-obsNum*20;
            bool toggleColor = NO;
            int * myColor;
            
            for(int i = 0; i < obsNum; i++){
                for(int k = 0; k < obsNum; k++){
                    myColor = (toggleColor) ? kColorOrange :  kColorBlack;
                    
                    [m spawnObstacleDestructible:CGRectMake((m.sizes.fieldWidth/2- k*obsWidth - k*obsPaddingW)+ obsWidth*obsNum, (m.sizes.fieldHeight/2- i*obsWidth - i*obsPaddingH)+obsWidth*obsNum, 25, 25) withColorType:myColor andLifes:3];
                    toggleColor=!toggleColor;
                }
            }
            
        } break;
            
        case 5: // gemischt destructable & fixed
        {
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeAll;
            
            //fix obstacles
            int obsWidth = 40;
            int xMod = 100;
            int initialY = 15;
            int fixObsYMod = m.sizes.fieldHeight/4;
            int screenCenter = [m getScreenCenterForWidth:obsWidth];
            
            for(int i = 0; i < 4; i++){
                [m spawnObstacleSolid:CGRectMake(screenCenter - xMod, initialY + fixObsYMod * i, obsWidth,obsWidth)];
                [m spawnObstacleSolid:CGRectMake(screenCenter + xMod, initialY + fixObsYMod * i, obsWidth,obsWidth)];
            };
            
            //destructables
            obsWidth = 30;
            xMod = 35;
            initialY = 20;
            screenCenter = [m getScreenCenterForWidth:obsWidth];
            fixObsYMod = 55;
            
            [m spawnObstacleDestructible:CGRectMake(screenCenter,       initialY,               obsWidth,obsWidth) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(screenCenter - xMod,initialY +fixObsYMod,   obsWidth,obsWidth) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(screenCenter + xMod,initialY +fixObsYMod,   obsWidth,obsWidth) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(screenCenter,       initialY +fixObsYMod*2, obsWidth,obsWidth) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(screenCenter - xMod,initialY +fixObsYMod*3, obsWidth,obsWidth) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(screenCenter + xMod,initialY +fixObsYMod*3, obsWidth,obsWidth) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(screenCenter,       initialY +fixObsYMod*4, obsWidth,obsWidth) withColorType:kColorBlue andLifes:4];
            
            
        } break;
        case 6:  { //Portal 1, mittiger block, links und rechts 2 portale
            
            int xOffset =100;
            int portalW = 16; int portalH = 16;
            int screenCenterW = [m getScreenCenterForWidth :portalW];
            int screenCenterH = [m getScreenCenterForHeight:32];
            int fixObsYMod = 80;
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth :40], 0, 40, m.sizes.fieldHeight)];
            
            [m spawnPortalRandomColor:CGRectMake(screenCenterW-xOffset, screenCenterH-fixObsYMod, portalW,portalH) out:portalOutLeft in:portalInLeft axis:portalAxisUnchanged];
            [m spawnPortalRandomColor:CGRectMake(screenCenterW+xOffset, screenCenterH+fixObsYMod, portalW,portalH) out:portalOutRight in:portalInRight axis:portalAxisUnchanged];
            [m spawnPortalRandomColor:CGRectMake(screenCenterW-xOffset, screenCenterH+fixObsYMod, portalW,portalH) out:portalOutLeft in:portalInLeft axis:portalAxisUnchanged];
            [m spawnPortalRandomColor:CGRectMake(screenCenterW+xOffset, screenCenterH-fixObsYMod, portalW,portalH) out:portalOutRight in:portalInRight axis:portalAxisUnchanged];
            break;
        }
            
        case 7: {
            [m spawnObstacles:1 random:NO obstacle:CGRectMake((m.sizes.fieldWidth/2), 0, 20, 120) andIsDestructible:NO color: kColorBlack andLifes:0];
            [m spawnObstacles:1 random:NO obstacle:CGRectMake((m.sizes.fieldWidth/2), 180, 20, 120) andIsDestructible:NO color: kColorBlack andLifes:0];
            
            [m spawnPortalRandomColor: CGRectMake((m.sizes.fieldWidth/2) -100, 140, 4, 18) out:portalOutLeft in:portalInBoth axis:portalAxisRandom];
            [m spawnPortalRandomColor: CGRectMake((m.sizes.fieldWidth/2) - 40, 140, 4, 18) out:portalOutRight in:portalInBoth axis:portalAxisStraight];
            
            [m spawnPortalRandomColor: CGRectMake((m.sizes.fieldWidth/2) +110, 140, 4, 18) out:portalOutRight in:portalInBoth axis:portalAxisRandom];
            [m spawnPortalRandomColor: CGRectMake((m.sizes.fieldWidth/2) + 40, 140, 4, 18) out:portalOutLeft in:portalInBoth axis:portalAxisStraight];
            
            break;
        }
        case 8:{
            //offenes feld mit portalen und farbigen bloecken
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeAll;
            
            int xOffset = 120;
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:20] - xOffset,[m getScreenCenterForHeight:200],20,200)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:20] + xOffset,[m getScreenCenterForHeight:200],20,200)];
            
            xOffset = 90;
            [m spawnObstacleDestructible:CGRectMake([m getScreenCenterForWidth:25] - xOffset,[m getScreenCenterForHeight:25],25,25) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake([m getScreenCenterForWidth:25] + xOffset,[m getScreenCenterForHeight:25],25,25) withColorType:kColorPurple andLifes:4];
            
            xOffset = 40;
            int yOffset = 130;
            [m spawnPortal: CGPointMake([m getScreenCenterFor:PORTALS mode:kWidth],[m getScreenCenterFor:PORTALS mode:kHeight] - yOffset) withColorType:kColorPurple out:portalOutBoth in:portalInBoth axis:portalAxisDown];
            [m spawnPortal: CGPointMake([m getScreenCenterFor:PORTALS mode:kWidth]+ xOffset ,[m getScreenCenterFor:PORTALS mode:kHeight]) withColorType:kColorPurple out:portalOutRight in:portalInBoth axis:portalAxisStraight];

            [m spawnPortal: CGPointMake([m getScreenCenterFor:PORTALS mode:kWidth],[m getScreenCenterFor:PORTALS mode:kHeight]+yOffset) withColorType:kColorBlue out:portalOutBoth in:portalInBoth axis:portalAxisUp];
            
            [m spawnPortal: CGPointMake([m getScreenCenterFor:PORTALS mode:kWidth] - xOffset,[m getScreenCenterFor:PORTALS mode:kHeight])withColorType:kColorBlue out:portalOutLeft in:portalInBoth axis:portalAxisStraight];
            break;
        }
            
        case 9:{//richtiges portal muss fuer block getroffen werden
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeAll;
            
            [m spawnObstacleSolid:CGRectMake(184,10,18,75)];
            [m spawnObstacleSolid:CGRectMake(203,10,75,18)];
            [m spawnObstacleSolid:CGRectMake(203,68,75,18)];

            [m spawnObstacleDestructible:CGRectMake(215,38,20,20) withColorType:kColorRed andLifes:4];

            [m spawnObstacleSolid:CGRectMake(300,275,75,18)];

            [m spawnPortal: CGPointMake(260,122) withColorType:kColorBlue out:portalOutLeft in:portalInBoth axis:portalAxisRandom];
            [m spawnPortal: CGPointMake(305,249) withColorType:kColorBlue out:portalOutRight in:portalInBoth axis:portalAxisStraight];
            
            [m spawnPortal: CGPointMake(267,40) withColorType:kColorRed out:portalOutLeft in:portalInBoth axis:portalAxisStraight];
            [m spawnPortal: CGPointMake(320,172) withColorType:kColorRed out:portalOutRight in:portalInBoth axis:portalAxisRandom];

            [m spawnPortal: CGPointMake(305,40) withColorType:kColorGreen out:portalOutRight in:portalInBoth axis:portalAxisStraight];
            [m spawnPortal: CGPointMake(260,172) withColorType:kColorGreen out:portalOutLeft in:portalInBoth axis:portalAxisRandom];
            
            [m spawnPortal: CGPointMake(267,248) withColorType:kColorOrange out:portalOutLeft in:portalInBoth axis:portalAxisStraight];
            [m spawnPortal: CGPointMake(320,122) withColorType:kColorOrange out:portalOutRight in:portalInBoth axis:portalAxisRandom];
            
            [m spawnObstacleSolid:CGRectMake(300,217,75,18)];
            [m spawnObstacleSolid:CGRectMake(376,218,18,75)];
            [m spawnObstacleDestructible:CGRectMake(343,245,20,20) withColorType:kColorBlue andLifes:4];

            [m spawnObstacleSolid:CGRectMake(300,10,75,18)];
            [m spawnObstacleSolid:CGRectMake(300,68,75,18)];

            [m spawnObstacleSolid:CGRectMake(376,10,18,75)];
            [m spawnObstacleDestructible:CGRectMake(343,38,20,20) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleSolid:CGRectMake(203,217,75,18)];
            [m spawnObstacleSolid:CGRectMake(203,275,75,18)];
            [m spawnObstacleSolid:CGRectMake(184,218,18,75)];
            [m spawnObstacleDestructible:CGRectMake(215,245,20,20) withColorType:kColorOrange andLifes:4];
            break;
        }
        case 10:{
            //viele bloecke und portale
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeAll;
            int xOffset = 20;
            [m spawnObstacleDestructible:CGRectMake( -xOffset +234,23,25,25) withColorType:kColorBlue andLifes:2];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +364,151,20,20) withColorType:kColorRed andLifes:2];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +273,213,50,50) withColorType:kColorPurple andLifes:4];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +306,32,60,60) withColorType:kColorRed andLifes:4];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +259,132,40,40) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +387,224,35,35) withColorType:kColorGreen andLifes:3];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +177,69,40,40) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +183,152,25,25) withColorType:kColorRed andLifes:2];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +155,225,40,40) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +409,98,30,30) withColorType:kColorPurple andLifes:3];
            [m spawnObstacleDestructible:CGRectMake( -xOffset +411,22,15,15) withColorType:kColorBlue andLifes:1];
            
            [m spawnPortal: CGPointMake( -xOffset +404,55) withColorType:kColorGreen out:portalOutLeft in:portalInBoth axis:portalAxisRandom];
            [m spawnPortal: CGPointMake( -xOffset +230,123) withColorType:kColorGreen out:portalOutBoth in:portalInBoth axis:portalAxisRandom];
            
            [m spawnPortal: CGPointMake( -xOffset +291,11) withColorType:kColorBlue out:portalOutBoth in:portalInBoth axis:portalAxisRandom];
            [m spawnPortal: CGPointMake( -xOffset +297,185) withColorType:kColorBlue out:portalOutBoth in:portalInBoth axis:portalAxisRandom];
            
            [m spawnPortal: CGPointMake( -xOffset +330,107) withColorType:kColorRed out:portalOutBoth in:portalInBoth axis:portalAxisRandom];
            [m spawnPortal: CGPointMake( -xOffset +415,177) withColorType:kColorRed out:portalOutLeft in:portalInBoth axis:portalAxisRandom];
            
            [m spawnPortal: CGPointMake( -xOffset +230,231) withColorType:kColorPurple out:portalOutBoth in:portalInBoth axis:portalAxisRandom];
            [m spawnPortal: CGPointMake( -xOffset +189,25) withColorType:kColorPurple out:portalOutRight in:portalInBoth axis:portalAxisRandom];
            
            break;
        }
        case 11: {
            [m spawnGravityFieldAtPosition:CGPointMake([m getScreenCenterForWidth:m.sizes.gravityFieldDefaultSize.width],[m getScreenCenterForHeight:m.sizes.gravityFieldDefaultSize.height])];
            [m spawnObstacleSolid:CGRectMake(305,37,25,25)];
            [m spawnObstacleSolid:CGRectMake(267,70,40,40)];
            [m spawnObstacleSolid:CGRectMake(205,169,40,40)];
            [m spawnObstacleSolid:CGRectMake(183,216,25,25)];
            [m spawnObstacleSolid:CGRectMake(343,24,15,15)];
            [m spawnObstacleSolid:CGRectMake(149,234,15,15)];
            [m spawnObstacleSolid:CGRectMake(382,32,8,8)];
            [m spawnObstacleSolid:CGRectMake(124,225,8,8)];
            [m spawnObstacleSolid:CGRectMake(331,162,40,40)];
            [m spawnObstacleSolid:CGRectMake(377,209,25,25)];
            [m spawnObstacleSolid:CGRectMake(396,244,15,15)];
            [m spawnObstacleSolid:CGRectMake(387,270,8,8)];
            break;
        }
        case 12:{
            int xOffset = 30;
            //Mauer mit luecke, die nur durch gravity fields umgangen werden kann
            [m spawnGravityFieldAtPosition:CGPointMake(230 -xOffset,187)];
            [m spawnObstacleSolid:CGRectMake(240 -xOffset,1,40,195)];
            [m spawnObstacleSolid:CGRectMake(350 -xOffset,104,40,195)];
            [m spawnGravityFieldAtPosition:CGPointMake(280 -xOffset,-7)];
            break;
        }
            
        case 13:
            //gravity field in der mitte, portale aussenherum
            [m spawnGravityFieldAtPosition:CGPointMake(221,89)];
            
            [m spawnPortal: CGPointMake(101,40) withColorType: kColorBlack out:portalOutRight in:portalInBoth axis:portalAxisRandom];
            [m spawnPortal: CGPointMake(288,212) withColorType: kColorBlack out:portalOutBoth in:portalInBoth axis:portalAxisRandom];
            
            [m spawnPortal: CGPointMake(285,87) withColorType: kColorBlack out:portalOutBoth in:portalInBoth axis:portalAxisUnchanged];
            [m spawnPortal: CGPointMake(467,207) withColorType: kColorBlack out:portalOutLeft in:portalInBoth axis:portalAxisUnchanged];
            
            [m spawnPortal: CGPointMake(467,40) withColorType: kColorBlack out:portalOutLeft in:portalInBoth axis:portalAxisRandom];
            [m spawnPortal: CGPointMake(104,237) withColorType: kColorBlack out:portalOutRight in:portalInBoth axis:portalAxisRandom];
            break;
            
        case 14:{
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeAll;

            [m spawnGravityFieldAtPosition:[m getScreenCenterPointForWidth:m.sizes.gravityFieldDefaultSize.width Height:m.sizes.gravityFieldDefaultSize.height]];
            
            int xOff = 155;
            int yOff = 20;
            
            // Portals
            [m spawnPortal: CGPointMake(m.sizes.fieldWidth-xOff-m.sizes.portalDefaultSize.width, yOff) withColorType: kColorBlue out:portalOutLeft in:portalInBoth axis:portalAxisStraight];
            [m spawnPortal: CGPointMake(m.sizes.fieldWidth-xOff-m.sizes.portalDefaultSize.width, m.sizes.fieldHeight-yOff-m.sizes.portalDefaultSize.height) withColorType: kColorRed out:portalOutRight in:portalInBoth axis:portalAxisUp];
            [m spawnPortal: CGPointMake(xOff, yOff) withColorType: kColorRed out:portalOutLeft in:portalInBoth axis:portalAxisDown];
            [m spawnPortal: CGPointMake(xOff,m.sizes.fieldHeight-yOff-m.sizes.portalDefaultSize.height) withColorType: kColorBlue out:portalOutRight in:portalInBoth axis:portalAxisStraight];
            
            [m spawnObstacleDestructible:CGRectMake([m getScreenCenterForWidth:40] - 30, 5, 40,40) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake([m getScreenCenterForWidth:40] + 30, 5, 40,40) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake([m getScreenCenterForWidth:40] - 30, m.sizes.fieldHeight-40-5, 40,40) withColorType:kColorRed andLifes:4];
            [m spawnObstacleDestructible:CGRectMake([m getScreenCenterForWidth:40] + 30, m.sizes.fieldHeight-40-5, 40,40) withColorType:kColorRed andLifes:4];

            xOff+=40;
            yOff+=30;
            [m spawnObstacleSolid:CGRectMake(m.sizes.fieldWidth-xOff-20,m.sizes.fieldHeight-yOff-85, 20,85)];
            [m spawnObstacleSolid:CGRectMake(m.sizes.fieldWidth-xOff-20,yOff,20,85)];
            [m spawnObstacleSolid:CGRectMake(xOff,m.sizes.fieldHeight-yOff-85,20,85)];
            [m spawnObstacleSolid:CGRectMake(xOff,yOff,20,85)];

            } break;
        case 15:
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeAll;
            
            [m spawnPortal: CGPointMake(412,242) withColorType:kColorBlue out:portalOutLeft in:portalInBoth axis:portalAxisUp];
            [m spawnPortal: CGPointMake(162,47) withColorType:kColorBlue out:portalOutRight in:portalInBoth axis:portalAxisDown];

            [m spawnPortal: CGPointMake(162,242) withColorType:kColorRed out:portalOutRight in:portalInBoth axis:portalAxisUp];
            [m spawnPortal: CGPointMake(412,47) withColorType:kColorRed out:portalOutLeft in:portalInBoth axis:portalAxisDown];
            
            [m spawnGravityFieldAtPosition:CGPointMake([m getScreenCenterForWidth:128],[m getScreenCenterForHeight:128])];
            [m spawnObstacleDestructible:CGRectMake(240,25,40,40) withColorType:kColorRed andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(240,240,40,40) withColorType:kColorRed andLifes:4];
            [m spawnObstacleSolid:CGRectMake(385,120,40,40)];
            [m spawnObstacleSolid:CGRectMake(140,120,40,40)];
            
            [m spawnObstacleSolid:CGRectMake(433,115,5,50)];
            [m spawnObstacleSolid:CGRectMake(228,20,5,50)];
            [m spawnObstacleSolid:CGRectMake(128,115,5,50)];
            [m spawnObstacleSolid:CGRectMake(333,20,5,50)];
            [m spawnObstacleSolid:CGRectMake(228,235,5,50)];
            [m spawnObstacleSolid:CGRectMake(333,235,5,50)];
            [m spawnObstacleSolid:CGRectMake(380,168,50,5)];
            [m spawnObstacleSolid:CGRectMake(380,108,50,5)];
            [m spawnObstacleSolid:CGRectMake(135,108,50,5)];
            [m spawnObstacleSolid:CGRectMake(135,168,50,5)];
            [m spawnObstacleSolid:CGRectMake(238,13,90,5)];
            [m spawnObstacleSolid:CGRectMake(238,288,90,5)];
            [m spawnObstacleDestructible:CGRectMake(285,240,40,40) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(285,25,40,40) withColorType:kColorBlue andLifes:4];
            break;
        case 16: //Ballcannon in luecke zwischen wand in der mitte
            [m spawnObstacleSolid:CGRectMake(265,175,40,125)];
            [m spawnObstacleSolid:CGRectMake(264,0,40,125)];
            [m spawnBallCanon:CGPointMake([m getScreenCenterForWidth:32],[m getScreenCenterForHeight:32])];
           
            int xOff = 180;
            int yOff = 100;
            [m spawnPortal: CGPointMake(xOff,yOff) withColorType:kColorOrange out:portalOutRight in:portalInBoth axis:portalAxisDown];
            [m spawnPortal: CGPointMake(xOff,m.sizes.fieldHeight-yOff-m.sizes.portalDefaultSize.height) withColorType:kColorOrange out:portalOutRight in:portalInBoth axis:portalAxisUp];
           
            [m spawnPortal: CGPointMake(m.sizes.fieldWidth-xOff,yOff) withColorType:kColorGreen out:portalOutLeft in:portalInBoth axis:portalAxisDown];
            [m spawnPortal: CGPointMake(m.sizes.fieldWidth-xOff,m.sizes.fieldHeight-yOff-m.sizes.portalDefaultSize.height) withColorType:kColorGreen out:portalOutLeft in:portalInBoth axis:portalAxisUp];
            
            break;
        case 17:
            [m spawnBallCanon:CGPointMake(267,48)];
            [m spawnBallCanon:CGPointMake(267,219)];
            [m spawnObstacleDestructible:CGRectMake(318,180,20,20) withColorType:kColorRed andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(230,180,20,20) withColorType:kColorRed andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(318,100,20,20) withColorType:kColorRed andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(230,100,20,20) withColorType:kColorRed andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(318,270,20,20) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(229,270,20,20) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(318,10,20,20) withColorType:kColorBlue andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(229,10,20,20) withColorType:kColorBlue andLifes:4];
            [m spawnBallCanon:CGPointMake(352,134)];
            [m spawnBallCanon:CGPointMake(182,134)];
            [m spawnObstacleDestructible:CGRectMake(148,180,20,20) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(148,100,20,20) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(400,100,20,20) withColorType:kColorGreen andLifes:4];
            [m spawnObstacleDestructible:CGRectMake(400,180,20,20) withColorType:kColorGreen andLifes:4];
            [m spawnBallCanon:CGPointMake(267,134)];
            break;
        case 18:
            [m spawnBallCanon:CGPointMake(249,114)];
            [m spawnBallCanon:CGPointMake(284,114)];
            [m spawnBallCanon:CGPointMake(249,154)];
            [m spawnBallCanon:CGPointMake(284,154)];
            [m spawnBallCanon:CGPointMake(266,66)];
            [m spawnBallCanon:CGPointMake(267,203)];
            [m spawnObstacleSolid:CGRectMake(178,145,10,10)];
            [m spawnObstacleSolid:CGRectMake(381,145,10,10)];
            [m spawnObstacleSolid:CGRectMake(210,145,10,10)];
            [m spawnObstacleSolid:CGRectMake(346,145,10,10)];
            [m spawnObstacleSolid:CGRectMake(347,195,10,10)];
            [m spawnGravityFieldAtPosition:CGPointMake(220,-32)];
            [m spawnGravityFieldAtPosition:CGPointMake(219,204)];
            [m spawnObstacleSolid:CGRectMake(210,95,10,10)];
            [m spawnObstacleSolid:CGRectMake(346,95,10,10)];
            [m spawnObstacleSolid:CGRectMake(144,26,10,10)];
            [m spawnObstacleSolid:CGRectMake(413,264,10,10)];
            [m spawnObstacleSolid:CGRectMake(414,25,10,10)];
            [m spawnObstacleSolid:CGRectMake(382,59,10,10)];
            [m spawnObstacleSolid:CGRectMake(381,231,10,10)];
            [m spawnObstacleSolid:CGRectMake(210,195,10,10)];
            [m spawnObstacleSolid:CGRectMake(177,227,10,10)];
            [m spawnObstacleSolid:CGRectMake(144,261,10,10)];
            [m spawnObstacleSolid:CGRectMake(179,58,10,10)];
            break;
        case 19:
        {
            int obsWidth = 10;
            int centerX = [m getScreenCenterForWidth:obsWidth];
            int centerY = [m getScreenCenterForHeight:obsWidth];
            
            [m spawnBallCanon:[m getScreenCenterPointForWidth:m.sizes.canonDefaultSize.width Height:m.sizes.canonDefaultSize.height]];
            
            int x, y;
            int length = 105;
            float angle = 0.0;
            float angle_stepsize = 0.15;
            
            // go through all angles from 0 to 2 * PI radians
            while (angle < 2 * M_PI)
            {
                // calculate x, y from a vector with known length and angle
                x = length * cos (angle);
                y = length * sin (angle);
                [m spawnObstacleSolid:CGRectMake(x + centerX,y + centerY,obsWidth,obsWidth)];
                angle += angle_stepsize;
            }
            
            [m spawnPortal: CGPointMake([m getScreenCenterFor:PORTALS mode:kWidth],12) withColorType:kColorRed out:portalOutBoth in:portalInBoth axis:portalAxisStraight];
            [m spawnPortal: CGPointMake([m getScreenCenterFor:PORTALS mode:kWidth]-80,[m getScreenCenterFor:PORTALS mode:kHeight]) withColorType:kColorRed out:portalOutRight in:portalInBoth axis:portalAxisRandom];
            [m spawnPortal: CGPointMake([m getScreenCenterFor:PORTALS mode:kWidth]+80,[m getScreenCenterFor:PORTALS mode:kHeight]) withColorType:kColorBlue out:portalOutLeft in:portalInBoth axis:portalAxisRandom];
            [m spawnPortal: CGPointMake([m getScreenCenterFor:PORTALS mode:kWidth], [m getScreenBottomForHeight:m.sizes.portalDefaultSize.height] - 12) withColorType:kColorBlue out:portalOutBoth in:portalInBoth axis:portalAxisStraight];
            break;
        }
        case 20:
        {
            [m spawnObstacleDestructible:CGRectMake(233,45,25,25) withColorType:kColorOrange andLifes:2];
            [m spawnObstacleDestructible:CGRectMake(303,138,25,25) withColorType:kColorRed andLifes:3];
            [m spawnObstacleSolid:CGRectMake(220,28,100,5)];
            [m spawnObstacleSolid:CGRectMake(283,120,50,5)];
            [m spawnObstacleSolid:CGRectMake(283,175,50,5)];
            [m spawnObstacleSolid:CGRectMake(215,33,5,50) ];
            [m spawnObstacleSolid:CGRectMake(192,219,5,50)];
            [m spawnBallCanon:CGPointMake(259,135)];
            [m spawnBallCanon:CGPointMake(311,42)];
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeAll;
            [m spawnObstacleSolid:CGRectMake(220,83,100,5)];
            [m spawnBallCanon:CGPointMake(276,42)];
            [m spawnObstacleSolid:CGRectMake(334,126,5,50)];
            [m spawnObstacleSolid:CGRectMake(197,214,150,5)];
            [m spawnObstacleDestructible:CGRectMake(204,231,25,25) withColorType:kColorGreen andLifes:1];
            [m spawnBallCanon:CGPointMake(280,228)];
            [m spawnObstacleSolid:CGRectMake(197,269,150,5)];
            [m spawnBallCanon:CGPointMake(245,228)];
            [m spawnBallCanon:CGPointMake(315,228)];

            
        } break;
            
        case 21:
        {
            int centerX = [m getScreenCenterForWidth:15];
            int centerY = [m getScreenCenterForHeight:15];
            int yOffset = 8;
            int xOffset = 90;
            for (int i = 0; i < 13; i++) {
                //[m spawnObstacle:CGRectMake(x,yOffset,10,15) withColorType: kColorBlack];
                [m spawnObstacleSolid:CGRectMake(centerX - xOffset,yOffset,10,15)];
                [m spawnObstacleSolid:CGRectMake(centerX + xOffset,yOffset,10,15)];
                yOffset += 30;
            }
            [m spawnCollectable: CGPointMake(centerX/2,centerY) withType:kCollectableSmallerBall reactivationTime:700];
            [m spawnCollectable: CGPointMake(centerX*1.5,centerY) withType:kCollectableSmallerBall reactivationTime:700];
            [m spawnBlackholeAtPosition:CGPointMake(220, 5) withBonusLevel:false];
            [m spawnBlackholeAtPosition:CGPointMake(220, 170) withBonusLevel:false];
            break;
        }
        case 22:
        {
            m.isWintypeDestroyObstacles = YES;
            m.destroyObstacleWinType = kDestroyObstacleWinTypeWithColor;
            m.destroyObsColorType =  kColorBlack;

            int size = (m.sizes.fieldHeight/8);
            int centerX = [m getScreenCenterForWidth:size];
            float yOffset = (m.sizes.fieldHeight/7.0);
            float xOffset = (m.sizes.fieldHeight/7.5);
            float startYOffset = 3;
            
            for (int i = 0; i < m.sizes.fieldHeight/size - 1; i++) {
                [m spawnObstacleDestructible:CGRectMake(centerX + xOffset * 2,startYOffset+yOffset * i,size,size) withColorType:kColorOrange andLifes:2];
                [m spawnObstacleDestructible:CGRectMake(centerX - xOffset * 2,startYOffset+yOffset * i,size,size) withColorType:kColorOrange andLifes:2];
                [m spawnObstacleDestructible:CGRectMake(centerX + xOffset,    startYOffset+yOffset * i,size,size) withColorType:kColorRed andLifes:3];
                [m spawnObstacleDestructible:CGRectMake(centerX - xOffset,    startYOffset+yOffset * i,size,size) withColorType:kColorRed andLifes:3];
                [m spawnObstacleDestructible:CGRectMake(centerX,              startYOffset+yOffset * i,size,size) withColorType:kColorBlack andLifes:4];
            }

            [m spawnCollectable: CGPointMake([m getScreenCenterForWidth:m.sizes.collectableDefaultSize.width]-120, m.sizes.fieldHeight/2+80) withType:kCollectableMultipleBalls reactivationTime:1500];
            [m spawnCollectable: CGPointMake([m getScreenCenterForWidth:m.sizes.collectableDefaultSize.width]-120, m.sizes.fieldHeight/2-80) withType:kCollectableMultipleBalls reactivationTime:1500];

            [m spawnCollectable: CGPointMake([m getScreenCenterForWidth:m.sizes.collectableDefaultSize.width]+120, m.sizes.fieldHeight/2+80) withType:kCollectableMultipleBalls reactivationTime:1500];
            [m spawnCollectable: CGPointMake([m getScreenCenterForWidth:m.sizes.collectableDefaultSize.width]+120, m.sizes.fieldHeight/2-80) withType:kCollectableMultipleBalls reactivationTime:1500];
            
            CGPoint portalCenter = [m getScreenCenterPointForWidth:m.sizes.portalDefaultSize.width Height:m.sizes.portalDefaultSize.height];
            portalCenter.x = portalCenter.x - 150;
            [m spawnPortal: portalCenter withColorType: kColorBlack out:portalOutBoth in:portalInBoth axis:portalAxisUnchanged];
            portalCenter.x = portalCenter.x + 300;
            [m spawnPortal: portalCenter withColorType: kColorBlack out:portalOutBoth in:portalInBoth axis:portalAxisUnchanged];
            break;
        }
        
        case 23: {
            // Obstalces
            int obsWidth = 32;
            int obsHeight = 32;
            int obsXpad = 30;
            int obsYpad = 24;
            int midPadY = 40;
            
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth]-obsXpad, obsYpad+midPadY, obsWidth, obsHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth]-obsXpad*4, obsYpad, obsWidth, obsHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth]+obsXpad*4, obsYpad, obsWidth, obsHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth]+obsXpad, obsYpad+midPadY, obsWidth, obsHeight)];

            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth]-obsXpad, m.sizes.fieldHeight-obsYpad-obsHeight-midPadY, obsWidth, obsHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth]-obsXpad*4, m.sizes.fieldHeight-obsYpad-obsHeight, obsWidth, obsHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth]+obsXpad*4, m.sizes.fieldHeight-obsYpad-obsHeight, obsWidth, obsHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:obsWidth]+obsXpad, m.sizes.fieldHeight-obsYpad-obsHeight-midPadY, obsWidth, obsHeight)];
            
            
            // Gravity Field
            [m spawnGravityFieldAtPosition:[m getScreenCenterPoint:m.sizes.gravityFieldDefaultSize]];
            
            // Collectable Stars
            [m spawnCollectable:[m getScreenCenterPointSize:m.sizes.collectableStar PaddingX:-30 Y:-10] withType:kCollectableStar reactivationTime:0 animationPath:[Model generateMovementPath:@0,@-80,  @0,@80,  nil] speed:.5];
            
            [m spawnCollectable:[m getScreenCenterPointSize:m.sizes.collectableStar PaddingX:30 Y:-10] withType:kCollectableStar reactivationTime:0 animationPath:[Model generateMovementPath:@0,@-80,  @0,@80,  nil] speed:.5];
            
            [m spawnCollectable:[m getScreenCenterPointSize:m.sizes.collectableStar PaddingX:-30 Y:10] withType:kCollectableStar reactivationTime:0 animationPath:[Model generateMovementPath:@0,@80,  @0,@-80, nil] speed:.5];
            
            [m spawnCollectable:[m getScreenCenterPointSize:m.sizes.collectableStar PaddingX:30 Y:10] withType:kCollectableStar reactivationTime:0 animationPath:[Model generateMovementPath:@0,@80,  @0,@-80,  nil] speed:.5];
            
            
            [m spawnCollectable:CGPointMake([m getScreenCenterForWidth:m.sizes.collectableStar.width]-120, 2) withType:kCollectableStar reactivationTime:0];
            [m spawnCollectable:CGPointMake([m getScreenCenterForWidth:m.sizes.collectableStar.width]+120, 2) withType:kCollectableStar reactivationTime:0];
            [m spawnCollectable:CGPointMake([m getScreenCenterForWidth:m.sizes.collectableStar.width],obsXpad+midPadY) withType:kCollectableStar reactivationTime:0];

            [m spawnCollectable:CGPointMake([m getScreenCenterForWidth:m.sizes.collectableStar.width]-120, [m getScreenBottomForHeight:m.sizes.collectableDefaultSize.height] - 2) withType:kCollectableStar reactivationTime:0];
            [m spawnCollectable:CGPointMake([m getScreenCenterForWidth:m.sizes.collectableStar.width]+120, [m getScreenBottomForHeight:m.sizes.collectableDefaultSize.height] - 2) withType:kCollectableStar reactivationTime:0];
            [m spawnCollectable:CGPointMake([m getScreenCenterForWidth:m.sizes.collectableStar.width], [m getScreenBottomForHeight:m.sizes.collectableDefaultSize.height]-obsXpad-midPadY) withType:kCollectableStar reactivationTime:0];
            
            
            
            // Win Tpye
            m.isWinTypeCollectStars = YES;
            m.collectedStarsNeeded = m.collectables.count;

        } break;
        
            
            
            
            
            
            
            
            
            
            
            
            
            
            
            
        case 40:
            // Curveball World
            // Sehr schwer
            // Ball can get trapped between the two small blocks
        {
            int objectHeight = 200;
            int objectWidth = 25;
            int rightObjectPadding = 50;
            int leftObjectPadding = -rightObjectPadding;
            int middleObjectWidth = 10;
            int middleObjectHeight = m.sizes.fieldHeight/2 - 25;
            
            int stopperObjectHeight = 15;
            int stopperObjectWidth = 10;
            int stopperPadRight = 50;
            int stopperPadleft = 80;
            
            
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:objectWidth] + rightObjectPadding, 50, objectWidth, objectHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:objectWidth] + leftObjectPadding, 50, objectWidth, objectHeight)];
            
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:middleObjectWidth], 0, middleObjectWidth, middleObjectHeight )];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:middleObjectWidth], [m getScreenBottomForHeight:middleObjectHeight], middleObjectWidth, middleObjectHeight)];
            
            //stopper lu left-upper
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:stopperObjectWidth] - stopperPadRight, 0 , stopperObjectWidth, stopperObjectHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:stopperObjectWidth] - stopperPadleft, 0 , stopperObjectWidth, stopperObjectHeight)];
            //stopper ll
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:stopperObjectWidth] - stopperPadRight, [m getScreenBottomForHeight:stopperObjectHeight], stopperObjectWidth, stopperObjectHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:stopperObjectWidth] - stopperPadleft, [m getScreenBottomForHeight:stopperObjectHeight], stopperObjectWidth, stopperObjectHeight)];
            //stopper ru
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:stopperObjectWidth] + stopperPadRight, 0, stopperObjectWidth, stopperObjectHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:stopperObjectWidth] + stopperPadleft, 0, stopperObjectWidth, stopperObjectHeight)];
            
            //stopper rl
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:stopperObjectWidth] + stopperPadRight, [m getScreenBottomForHeight:stopperObjectHeight], stopperObjectWidth, stopperObjectHeight)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:stopperObjectWidth] + stopperPadleft, [m getScreenBottomForHeight:stopperObjectHeight], stopperObjectWidth, stopperObjectHeight)];
        }
        case 41: //NUR ZWISCHENGESPEICHERT, KEINE OPTIONEN!
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:20], 0, 20, 60)];
            [m spawnObstacleSolid:CGRectMake([m getScreenCenterForWidth:20], m.sizes.fieldHeight - 60, 20, 60)];
            
            [m spawnPortal:CGPointMake([m getScreenCenterForWidth:4] + 30, 20) withColorType:kColorGreen out:portalOutRight in:portalInBoth axis:portalAxisStraight];
            [m spawnPortal:CGPointMake([m getScreenCenterForWidth:4] - 30, m.sizes.fieldHeight - 35) withColorType:kColorGreen out:portalOutRight in:portalInBoth axis:portalAxisStraight];
            
            [m spawnObstacleDestructible:CGRectMake([m getScreenCenterForWidth:30]-90,[m getScreenCenterForHeight:30],30,30) withColorType:kColorOrange andLifes:3];
            [m spawnObstacleDestructible:CGRectMake([m getScreenCenterForWidth:30]+90,[m getScreenCenterForHeight:30],30,30) withColorType:kColorOrange andLifes:3];
            
            [m spawnBallCanon:CGPointMake([m getScreenCenterForWidth:24], [m getScreenCenterForHeight:24])];
            
            // Collectables
            [m spawnCollectable:CGPointMake([m getScreenCenterForWidth:16] +33, m.sizes.fieldHeight-20) withType:kCollectableSmallerPaddle reactivationTime:2000];
            [m spawnCollectable:CGPointMake([m getScreenCenterForWidth:16] - 17, 20) withType:kCollectableBiggerPaddle reactivationTime:2000];
            break;
    }
}

+ (NSMutableDictionary *)getLevelSettings:(int)level {
    
    NSMutableDictionary *settings = [[NSMutableDictionary alloc] init];
    [settings setObject:[NSNumber numberWithInt:kGameModeLevel] forKey:GAME_MODE];
    [settings setObject:[NSNumber numberWithInt:level] forKey:CURRENTLEVEL];
    [settings setObject:[NSNumber numberWithInt:0] forKey:LEVELTIME];
    [settings setObject:[NSNumber numberWithInt:0] forKey:LEVELPINGPONGS];
    [settings setObject:[NSNumber numberWithInt:0] forKey:WINTYPE_STARS];
    
    switch (level) {
        case 1: // Done
            [settings setObject:[NSNumber numberWithInt: 50] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            [settings setObject:[NSString stringWithFormat:@"Welcome to Ontropy!"] forKey:LEVELDESC];
            break;
        case 2 : // Done
            [settings setObject:[NSNumber numberWithInt:50] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:2] forKey:LIFES];
            //[settings setObject:[NSNumber numberWithInt:25] forKey:LEVELPINGPONGS];
            [settings setObject:[NSString stringWithFormat:@"Portals teleport the ball."] forKey:LEVELDESC];
            break;
        case 3: // Done
            [settings setObject:[NSNumber numberWithInt:0] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            [settings setObject:[NSNumber numberWithInt:11] forKey:WINTYPE_DESTROY_OBSTACLES];
            
            [settings setObject:[NSString stringWithFormat:@"Destroy all orange obstacles to win."] forKey:LEVELDESC];
            break;
        case 4: // Done
            [settings setObject:[NSNumber numberWithInt:0] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            //[settings setObject:[NSNumber numberWithInt:9] forKey:WINTYPE_DESTROY_OBSTACLES];
            break;
        case 5:
            [settings setObject:[NSNumber numberWithInt:180] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 6:
            [settings setObject:[NSNumber numberWithInt:100] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:3] forKey:LIFES];
            break;
        case 7:
            [settings setObject:[NSNumber numberWithInt:100] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 8:
            [settings setObject:[NSNumber numberWithInt:200] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 9:
            [settings setObject:[NSNumber numberWithInt:30] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 10:
            [settings setObject:[NSNumber numberWithInt:80] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 11:
            [settings setObject:[NSNumber numberWithInt:250] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 12:
            [settings setObject:[NSNumber numberWithInt:250] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 13:
            [settings setObject:[NSNumber numberWithInt:180] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 14:
            [settings setObject:[NSNumber numberWithInt:120] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 15:
            [settings setObject:[NSNumber numberWithInt:250] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 16:
            [settings setObject:[NSNumber numberWithInt:200] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
        case 17:
            [settings setObject:[NSNumber numberWithInt:250] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
            
        case 18:
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            break;
            
        case 19:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 20:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 21:
        {
            [settings setObject:[NSNumber numberWithInt:100] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 22:
        {
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
            [settings setObject:[NSNumber numberWithInt:7] forKey:WINTYPE_DESTROY_OBSTACLES];
        } break;

        case 23:
            [settings setObject:[NSNumber numberWithInt:3] forKey:LIFES];
            [settings setObject:[NSNumber numberWithInt:10] forKey:WINTYPE_STARS];
            break;
            
        case 24:
        {
            [settings setObject:[NSNumber numberWithInt:30] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 25:
        {
            [settings setObject:[NSNumber numberWithInt:30] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 26:
        {
            [settings setObject:[NSNumber numberWithInt:30] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 27:
        {
            [settings setObject:[NSNumber numberWithInt:30] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 28:
        {
            [settings setObject:[NSNumber numberWithInt:30] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 29:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 31:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 32:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 33:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 34:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 35:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 36:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 37:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 38:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 39:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
        case 40:
        {
            [settings setObject:[NSNumber numberWithInt:300] forKey:SCORE];
            [settings setObject:[NSNumber numberWithInt:5] forKey:LIFES];
        } break;
            
            
        default:
            break;
    }
    
    // Debug settings --------------------
    if(kDebug == 1)
        [settings setObject:[NSNumber numberWithInt:0] forKey:SCORE];
    
    //    [settings setObject:[NSNumber numberWithInt:10] forKey:SCORE];
    //    [settings setObject:[NSNumber numberWithInt:100] forKey:SCORE];
    // ----------------------------------------------------------------
    return settings;
}

+ (NSMutableDictionary *) getRandomLevel {
    NSMutableDictionary *settings = [NSMutableDictionary dictionary];
    [settings setObject:[NSNumber numberWithInt:0] forKey:CURRENTLEVEL];
    [settings setObject:[NSNumber numberWithInt:kGameModeRandom] forKey:GAME_MODE];
    [settings setObject:[NSNumber numberWithInt:0] forKey:SCORE];
    [settings setObject:[NSNumber numberWithInt:15] forKey:LIFES];
    /* Start empty Game
     [settings setObject:[NSNumber numberWithInt:1] forKey:PORTALS];
     [settings setObject:[NSNumber numberWithInt:1] forKey:OBSTACLES];
     [settings setObject:[NSNumber numberWithInt:1] forKey:GRAVITY_FIELDS];
     [settings setObject:[NSNumber numberWithInt:1] forKey:CANONS];
     [settings setObject:[NSNumber numberWithInt:1] forKey:COLLECTABLES_SMALLER_PADDLE];
     [settings setObject:[NSNumber numberWithInt:1] forKey:COLLECTABLES_BIGGER_PADDLE];
     [settings setObject:[NSNumber numberWithInt:1] forKey:COLLECTABLES_LIFE];
     */
    return settings;
}

// Returns the costs of unlocking a new world
+ (int) getWorldCostsFor:(int) world {
    int c = 0;
    
    switch (world) {
        case 0:
            c = 0;
            break;
        case 1:
            c = 10;
            break;
        case 2:
            c = 20;
            break;
        case 3:
            c = 20;//30
            break;
        case 4:
            c = 40;
            break;
        case 5:
            c = 50;
            break;
        default:
            c = 999;
            break;
    }
    
    if(kDebug == 1) {
        c = 2;
    }
    return c;
}

// Returns the world number to a level number
+ (int)getWorldNumberForLevel:(int) levelNumber {
    int world = 0;

    if(kDebug != 1) {
     
    if(levelNumber < 10) // 10
        world = 0;
    else if(levelNumber < 20) // 20
        world = 1;
    else if(levelNumber < 30) // 30
        world = 2;
    else if(levelNumber < 40)
        world = 3;
    else if(levelNumber < 50)
        world = 4;
    else if(levelNumber < 60)
        world = 5;
    else if(levelNumber < 70)
        world = 6;
    else if(levelNumber < 80)
        world = 7;
    else if(levelNumber < 90)
        world = 8;
    else if(levelNumber < 100)
        world = 9;
    
    } else {
        if(levelNumber < 2)
            world = 0;
        else if(levelNumber < 4)
            world = 1;
        else if(levelNumber < 6)
            world = 2;
        else if(levelNumber < 8)
            world = 3;
        else if(levelNumber < 10)
            world = 4;
        else if(levelNumber < 12)
            world = 5;
        else if(levelNumber < 14)
            world = 6;
        else if(levelNumber < 16)
            world = 7;
        else if(levelNumber < 18)
            world = 8;
        else if(levelNumber < 20)
            world = 9;
    return world;
}

+(NSString*) getTutorialText:(int)level {
    NSString* tutorialText;
    switch (level) {
        case 1:
            tutorialText = @"Move the Paddle fast up or down on hit to curve the ball.";
            break;
            
        default:
            tutorialText = @"";
            break;
    }
    return tutorialText;
}

// Displays the unlock dialog
+ (void)unlockWorld:(int) currentlevel {
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    int currentWorld = [defaults integerForKey:CURRENTWORLD];
    int unlockedWorlds = [defaults integerForKey:UNLOCKEDWORLDS];
    int curr = [defaults integerForKey:UNLOCK_CURRENCY];
    int starsNeeded = [Levels getWorldCostsFor:unlockedWorlds+1];
    
    if(curr - starsNeeded > 0) {
        currentWorld++;
        unlockedWorlds++;
        [defaults setInteger:curr - starsNeeded forKey:UNLOCK_CURRENCY];
        [defaults setInteger: unlockedWorlds forKey:UNLOCKEDWORLDS];
        [defaults setInteger: currentWorld forKey:CURRENTWORLD];
        [defaults setInteger:currentlevel forKey:UNLOCKEDLEVELS];
        [defaults setBool:NO forKey: LAST_LEVEL_IS_FINISHED];
        [defaults synchronize];
    }
}
@end
