#!/bin/zsh

## remove all traces of an old, homegrown brew-autoupdater mechanism.
rm -f /Library/Management/ETHZ/Scripts/homebrew-updater.sh ||:
launchctl bootout system /Library/LaunchDaemons/ch.ethz.homebrew-autoupgrade.plist ||:
rm -f /Library/LaunchDaemons/ch.ethz.homebrew-autoupgrade.plist ||:
tail -n 300 /Library/Logs/ch.ethz.brew-autoupgrade.log>/Library/Logs/ch.ethz.brew-autoupgrade.log.tmp ||:
echo "\nUNINSTALLED AT $(date)\n\n">>/Library/Logs/ch.ethz.brew-autoupgrade.log.tmp ||:
mv /Library/Logs/ch.ethz.brew-autoupgrade.log.tmp /Library/Logs/ch.ethz.brew-autoupgrade.log ||:

# homebrew basic information gathering
if [ -f /opt/homebrew/bin/brew ] ; then homebrew_binary=/opt/homebrew/bin/brew ; else homebrew_binary=/usr/local/bin/brew ; fi 
homebrew_user=$(stat -f%u $homebrew_binary)
homebrew_shortname=$(id -P $homebrew_user|sed -e 's/:.*//')
homebrew_user_isadmin=False
if [[ $(dscl . -read /Groups/admin GroupMembership) =~ ".*$homebrew_shortname.*" ]] ; then homebrew_user_isadmin=True ; fi

# if the homebrew owner user is not an admin, we're done here
if [[ $homebrew_user_isadmin == "False" ]] ; then exit 0 ; fi 

## Make sure that homebrew autoupdate is installed and trusted, so the user can configure it
if [[ $(sudo -Hi -u \#$homebrew_user $homebrew_binary tap|grep -c 'domt4/autoupdate') == 0 ]] ; then 
    sudo -Hi -u \#$homebrew_user  $homebrew_binary tap domt4/autoupdate
    sudo -Hi -u \#$homebrew_user  $homebrew_binary trust --command domt4/autoupdate/autoupdate
fi

## make sure the homebrew ui app is installed as well - but only on macOS26+
majoros=$(defaults read /System/Library/CoreServices/SystemVersion ProductVersion|sed -e 's/\..*//')
if [[ $majoros -ge "26" ]] ; then 
    sudo -Hi -u \#$homebrew_user  $homebrew_binary install --cask homebrew-app -y
fi

exit 0
