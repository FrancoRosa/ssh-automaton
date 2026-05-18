# ssh-automaton
> This script automates actions on SBC executing commands and organizing the outputs

## Procedure 1
When running `uptime.sh` it goes ssh on every device in `devices.sh` the it responts the `uptime` of that device.. if the device is unreachable.. it responds as unreacheable, the result of the script, uptime or unreachable is saved as a csv (`uptime_response.csv`), where the first column is a `dips` name and the second is the result.


## Procedure 2
When running `connection.sh` it runs this command `curl -fsSL bit.ly/kncxx | bash` then it creates a `connection.csv` where the first column is a `dips` name and the second is the run or failed.. the script is similar to `update.sh` as you can tell.

## Procedure 3
Generalize the `update.sh` and `connection.sh` as `generic.sh` the result will go to result.csv but this time the generic will accept a command as an argument.. for instance 'sudo pm2 flush' and it should display the result of the command too on the screen  

## Authentication
When the ssh password is required, use the password stored on .env