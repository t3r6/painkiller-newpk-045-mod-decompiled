NewPKMenu = {
  bgStartFrame = {
    120,
    243,
    268
  },
  bgEndFrame = {
    180,
    267,
    291
  },
  fontBigSize = 36,
  backAction = "PainMenu:ApplySettings(true); PainMenu:ActivateScreen(MainMenu); PainMenu:ReloadFov()",
  applyAction = "PainMenu:ApplySettings(true); PainMenu:ApplyVideoSettings(); PainMenu:ReloadBrightskins(); PMENU.SetItemVisibility('ApplyButton',false)",
  items = {
    GeneralTab = {
      type = MenuItemTypes.TabGroup,
      x = 122,
      y = 70,
      width = 750,
      height = 450,
      visible = true,
      align = MenuAlign.Left,
      items = {
        Showping = {
          type = MenuItemTypes.Checkbox,
          text = "Show Ping/PL",
          desc = "Show Ping and PacketLoss",
          option = "Showping",
          valueOn = true,
          valueOff = false,
          x = 530,
          y = 290,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Showfps = {
          type = MenuItemTypes.Checkbox,
          text = TXT.Menu.Showfps,
          desc = TXT.Menu.Showfps,
          option = "ShowFPS",
          valueOn = true,
          valueOff = false,
          x = 150,
          y = 330,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Showtimer = {
          type = MenuItemTypes.Checkbox,
          text = TXT.Menu.Showtimer,
          desc = TXT.Menu.Showtimer,
          option = "ShowTimer",
          valueOn = true,
          valueOff = false,
          x = 150,
          y = 370,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        ShowTimerCountUp = {
          type = MenuItemTypes.Checkbox,
          text = "Timer CountUp",
          desc = TXT.Menu.ShowTimerCountUp,
          option = "ShowTimerCountUp",
          valueOn = true,
          valueOff = false,
          x = 150,
          y = 410,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Hudtimerpos = {
          type = MenuItemTypes.TextButtonEx,
          text = TXT.Menu.Hudtimerpos,
          desc = "Set Timer position",
          option = "HUD_Timer_Pos_X",
          values = {
            1,
            2,
            3
          },
          visible = {
            TXT.Menu.Left,
            TXT.Menu.Center,
            TXT.Menu.Right
          },
          x = 150,
          y = 150,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Currentweaponicon = {
          type = MenuItemTypes.Checkbox,
          text = TXT.Menu.Currentweaponicon,
          desc = TXT.Menu.Currentweaponicon,
          option = "HUD_CurrentWeapon_Icon",
          valueOn = true,
          valueOff = false,
          x = 530,
          y = 410,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Coloredicons = {
          type = MenuItemTypes.Checkbox,
          text = "Colored Icons",
          desc = "Set Colored or Normal Icons",
          option = "Coloredicons",
          valueOn = true,
          valueOff = false,
          x = 150,
          y = 290,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        AmmolistPos = {
          type = MenuItemTypes.TextButtonEx,
          text = TXT.Menu.AmmoList_Pos,
          desc = "Choose where/if to Show Ammo List",
          option = "HUD_AmmoList_Pos",
          values = {
            1,
            2,
            3
          },
          visible = {
            TXT.Menu.Left,
            TXT.Menu.Right,
            TXT.Menu.Off
          },
          x = 150,
          y = 200,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Drawscores = {
          type = MenuItemTypes.Checkbox,
          text = TXT.Menu.Drawscores,
          desc = TXT.Menu.Drawscores,
          option = "HUD_Scores_Show",
          valueOn = true,
          valueOff = false,
          x = 530,
          y = 370,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Fragmessages = {
          type = MenuItemTypes.Checkbox,
          text = "Frag Messages",
          desc = "Show a message when you make a kill",
          option = "Fragmessages",
          valueOn = true,
          valueOff = false,
          x = 530,
          y = 330,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        }
      }
    },
    AdvancedTab = {
      type = MenuItemTypes.TabGroup,
      x = 122,
      y = 70,
      width = 750,
      height = 450,
      visible = false,
      align = MenuAlign.Right,
      items = {
        Enemycolor = {
          type = MenuItemTypes.TextButtonEx,
          text = "Enemy Brightskin Color",
          desc = "Choose your Enemy Brightskin Color",
          option = "BrightskinEnemy",
          values = {
            "Red",
            "White",
            "Blue",
            "Green",
            "Magenta",
            "Cyan",
            "Yellow",
            "Black",
            "Pink",
            "Orange"
          },
          visible = {
            TXT.Menu.Red1,
            TXT.Menu.White1,
            TXT.Menu.Blue1,
            TXT.Menu.Green1,
            TXT.Menu.Magenta1,
            TXT.Menu.Cyan1,
            TXT.Menu.Yellow1,
            TXT.Menu.Black1,
            "Pink",
            "Orange"
          },
          x = 150,
          y = 150,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Teamcolor = {
          type = MenuItemTypes.TextButtonEx,
          text = "Team Brightskin Color",
          desc = "Choose your Team Brightskin Color",
          option = "BrightskinTeam",
          values = {
            "Red",
            "White",
            "Blue",
            "Green",
            "Magenta",
            "Cyan",
            "Yellow",
            "Black",
            "Pink",
            "Orange"
          },
          visible = {
            TXT.Menu.Red1,
            TXT.Menu.White1,
            TXT.Menu.Blue1,
            TXT.Menu.Green1,
            TXT.Menu.Magenta1,
            TXT.Menu.Cyan1,
            TXT.Menu.Yellow1,
            TXT.Menu.Black1,
            "Pink",
            "Orange"
          },
          x = 150,
          y = 200,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        MaxFpsMP = {
          type = MenuItemTypes.Slider,
          text = TXT.Menu.MaxFpsMP,
          desc = "Set Max FPS in Game",
          option = "MaxFpsMP",
          minValue = 50,
          maxValue = 150,
          x = 150,
          y = 400,
          action = "",
          applyRequired = false
        },
        Fov = {
          type = MenuItemTypes.Slider,
          text = "Fov",
          desc = "Set your Field Of View",
          option = "FOV",
          minValue = 50,
          maxValue = 150,
          x = 150,
          y = 460,
          action = "",
          applyRequired = false
        },
        HitSounds = {
          type = MenuItemTypes.Checkbox,
          text = "HitSounds",
          desc = "HitSounds on/off",
          option = "HitSounds",
          valueOn = true,
          valueOff = false,
          x = 150,
          y = 310,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Smoke = {
          type = MenuItemTypes.Checkbox,
          text = "Smoke",
          desc = "Smoke visual effects on/off",
          option = "Smoke",
          valueOn = true,
          valueOff = false,
          x = 150,
          y = 270,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        Explosions = {
          type = MenuItemTypes.Checkbox,
          text = "Explosions",
          desc = "Explosion visual effects on/off",
          option = "Explosions",
          valueOn = true,
          valueOff = false,
          x = 530,
          y = 310,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        },
        AutoScreenshot = {
          type = MenuItemTypes.Checkbox,
          text = "AutoScreenshot",
          desc = "take a screenshot at the end of the match",
          option = "AutoScreenshot",
          valueOn = true,
          valueOff = false,
          x = 530,
          y = 270,
          action = "",
          align = MenuAlign.None,
          applyRequired = false
        }
      }
    },
    GeneralSettings = {
      text = "HUD",
      desc = "NewPK HUD Options",
      x = 212,
      y = 96,
      align = MenuAlign.Center,
      action = "PainMenu:HideTabGroup(PainMenu.currScreen.items.AdvancedTab, 'AdvancedTab'); PainMenu:ShowTabGroup(PainMenu.currScreen.items.GeneralTab, 'GeneralTab')",
      sndAccept = "menu/magicboard/card-take",
      fontBigSize = 26
    },
    AdvancedSettings = {
      text = "Misc",
      desc = "NewPK Misc Options",
      x = 392,
      y = 96,
      align = MenuAlign.Center,
      action = "PainMenu:HideTabGroup(PainMenu.currScreen.items.GeneralTab, 'GeneralTab'); PainMenu:ShowTabGroup(PainMenu.currScreen.items.AdvancedTab, 'AdvancedTab')",
      sndAccept = "menu/magicboard/card-take",
      fontBigSize = 26
    }
  }
}
