# Scripts

The main file of this folder is `check_repositories.dart`. This file is used to check if the publish_to url of the packages in the `packages` folder is correct. The script is executed by running the following command:

```bash
dart run scripts/check_repositories.dart <publish_to_url>
```

where `<publish_to_url>` is the publish_to url of the packages in the `packages` folder.

## checkrepositories.sh

This script is placed here as a reference for the `check_repositories.dart` script.

In a melos environment, this script isn't supported. The `check_repositories.dart` script is used instead.

This script is used to check if the publish_to url of the packages in the `packages` folder is correct. The script is executed by running the following command:

```bash
sh scripts/checkrepositories.sh <publish_to_url>
```

where `<publish_to_url>` is the publish_to url of the packages in the `packages` folder.
