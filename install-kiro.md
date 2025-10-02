# Install Kiro from Command line

you can run this from ssh

 1. Install curl (bookworm lite won't have it) `sudo apt install curl`
 1. Install git `sudo apt install git`
 1. curl -fsSL https://raw.githubusercontent.com/abhilashiig/kiro-ide-linux-installation/main/clone-and-install-kiro.sh | bash

 Often there are libraries missing. launch Kiro from the terminal to see what libraries are missing


I've had to 

`sudo apt install -y libnspr4 libnss3 libasound2 xdg-utils`


Install GitHub CLI
`sudo apt install gh`

This creates a new repo on GitHub from your local repo:
`gh repo create my-new-repo --public --source=. --remote=origin --push`