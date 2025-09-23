# Kondwani Mtawali
# 09/22/2025
# Crontab Helper: Script that allows users to create cron jobs and validates user input 

# Prompt for program/command
read -p $'Greetings! What program would you like to schedule as a cronjob?\n [Enter a file path or command] \n' program

# Step 1: Validate if user input is a file/command
case "$program" in 
    /*|./*|../*) # File paths --> methods of generating input
        # Checks if program file exists and is executable. Converts $program to absolute path for clarity purposes
        if [ -f "$program" ] && [ -x "$program" ]; then 
            program=$(realpath "$program")
        else 
            echo "Invalid Input: Not executable or file does not exist"
        fi
        ;;
    *) # Commands
        # Checks if command exists, prevents unwanted output(>/dev/null 2>&1)
        if command -v "$program" >/dev/null 2>&1; then
            : # Command is valid, continue
        else
            echo "Invalid Input: Command does not exist"
        fi
        ;;
esac 

# Initialize cronjob fields with default values. Updated appropriately based on user input
minute_field="*"
hour_field="*"
day_field="*"
month_field="*"
dow_field="*"

# Step 2: Cronjob schedule configuration
# Obtaining user cronjob schedule configuration choices
read -p $'Perfect! Now that we have the program/command, let\'s determine the crontab\'s schedule.\n How often would you like your program to run? \n
*To input multiple schedule settings, separate input with spaces [e.g. A B E]\n
A) Minute \n
B) Hourly \n
C) Daily \n
D) Yearly \n
E) Day of Week \n \n' schedule

# Parsing user input(schedule)
IFS=' ' # Overrides bash's IFS variable to detect single space characters

# Looping through user choices(option)
for option in $schedule; do
    # Prompts for specific schedule config values based options inputted in schedule
    if [ "$option" = "A" ]; then
        while true; do
            read -p "Enter minutes (e.g. 5 for every 5 minutes, 0-59): " minutes
            # Validates minutes input: ensures no other input apart from numbers 0 to 59 [AI generated conditional statment] 
            if [[ "$minutes" =~ ^[0-9]+$ && "$minutes" -ge 0 && "$minutes" -le 59 ]] || [[ "$minutes" =~ ^\*/[0-9]+$ ]]; then
                minute_field="$minutes"
                break
            else
                echo "Invalid minutes value: $minutes (use a number 0-59)"
            fi
        done

    elif [ "$option" = "B" ]; then
        while true; do
            read -p "Enter hours (e.g. 2 for every 2 hours, 0-23): " hours
            # Validate hours input: ensures no other input apart from numbers 0 to 23 [AI generated conditional statment] 
            if [[ "$hours" =~ ^[0-9]+$ && "$hours" -ge 0 && "$hours" -le 23 ]] || [[ "$hours" =~ ^\*/[0-9]+$ ]]; then
                hour_field="$hours"
            break
            else
                echo "Invalid hours value: $hours (use a number 0-23)"
            fi
        done
    elif [ "$option" = "C" ]; then
        while true; do
            read -p "Enter day of month (e.g. 3 for every 3rd day, 1-31): " day
            # Validate day of month input: ensures no other input apart from numbers 0 to 31 [AI generated conditional statment]
            if [[ "$day" =~ ^[0-9]+$ && "$day" -ge 1 && "$day" -le 31 ]] || [[ "$day" =~ ^\*/[0-9]+$ ]]; then
                day_field="$day"
            break
            else
                echo "Invalid day of month: $day (use a number 1-31)"
            fi
        done
    elif [ "$option" = "D" ]; then
        while true; do
            read -p "Enter month (e.g. 1 for January, 1-12): " month
            # Validate month input: ensures no other input apart from numbers 0 to 12 [AI generated conditional statment]
            if [[ "$month" =~ ^[0-9]+$ && "$month" -ge 1 && "$month" -le 12 ]]; then
                month_field="$month"
            break
            else
                echo "Invalid month value: $month (use a number 1-12)"
            fi
        done
    elif [ "$option" = "E" ]; then
        while true; do
            read -p "Enter day of week (e.g 0 for Sunday, 1 for Monday, 0-6): " dow
            # Validate day of week input: ensures no other input apart from numbers 0 to 6 [AI generated conditional statment]
            if [[ "$dow" =~ ^[0-9]+$ && "$dow" -ge 0 && "$dow" -le 6 ]] || [[ "$dow" =~ ^\*/[0-9]+$ ]]; then
                dow_field="$dow"
            break
            else
                echo "Invalid day of week: $dow (use a number 0-6)"
            fi
        done 
    
    else
        echo "Invalid schedule option: $option"
    fi
done

# Step 3: Generating cronjob with schedule configurations & Printing Confirmation
# Combining all fields to generate cronjob
cron_job="$minute_field $hour_field $day_field $month_field $dow_field"

# Confirm with user before adding cronjob to crontab
echo -e "Below is your cronjob schedule: \n $cron_job $program"
read -p "CONFIRM? Do you want to add the cronjob to your cron tab? (y/n): " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    echo "Cancelled."
    exit 0
fi

# Add cron job to crontab("| crontab -" sends )
# Ignores error message from potential empty crontab
(crontab -l 2>/dev/null; echo "$cron_job $program") | crontab -

echo "Cron job successfully added to crontab: $cron_job $program"
echo "$confirmation"